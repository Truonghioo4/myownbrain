#!/usr/bin/env bun
/**
 * harness-retro — parse-transcripts.ts
 *
 * Layer 4 of agent-loop ("the system improving itself"): read the owner's own Claude Code
 * session transcripts (JSONL), strip the noise, redact secrets, and emit a COMPACT
 * digest of friction signals for Claude (Opus) to turn into a weekly retro.
 *
 * Raw JSONL is too noisy + huge for direct AI consumption, so this is the deterministic
 * preprocessor: stream line-by-line (never load a whole file), throw away tool-output
 * dumps / base64 / file reads, and keep only the moments that signal struggle.
 *
 * ── CONFIG ──────────────────────────────────────────────────────────────────────
 * Everything tunable lives in the CONFIG block right below. v1 is single-developer
 * (chủ brain). LATER this will be parameterized per-developer (point projectsRoot at each
 * dev's ~/.claude/projects) and eventually rolled up company-wide — but do NOT build
 * multi-user infra now; one obvious config block is the whole story for v1.
 *
 * Usage:
 *   bun parse-transcripts.ts                     # last 7d, all project dirs, default out
 *   bun parse-transcripts.ts --days 14           # custom lookback
 *   bun parse-transcripts.ts --out /tmp/x.json   # custom output path
 *   bun parse-transcripts.ts --only ceo-brain    # only project dirs whose name contains this
 *   bun parse-transcripts.ts --summary           # human-readable summary to stdout (debug)
 */

import * as fs from 'node:fs';
import * as path from 'node:path';
import * as os from 'node:os';
import * as readline from 'node:readline';

// ── CONFIG ────────────────────────────────────────────────────────────────────
// MyOwnBrain: Claude Code trên máy này chạy qua Orca, mỗi profile một home riêng
// (CLAUDE_CONFIG_DIR) → transcript nằm ở ~/.claude/projects VÀ ở từng profile. Quét hết.
const ORCA_PROFILES = path.join(os.homedir(), 'Library', 'Application Support', 'orca', 'claude-profiles');
const PROJECTS_ROOTS = [
  path.join(os.homedir(), '.claude', 'projects'),
  ...(fs.existsSync(ORCA_PROFILES)
    ? fs.readdirSync(ORCA_PROFILES).map((p) => path.join(ORCA_PROFILES, p, 'home', 'projects'))
    : []),
].filter((p) => fs.existsSync(p));

const CONFIG = {
  // Where Claude Code stores per-project session transcripts on this machine.
  projectsRoot: PROJECTS_ROOTS[0] ?? path.join(os.homedir(), '.claude', 'projects'),
  projectsRoots: PROJECTS_ROOTS,
  // Project dir bỏ qua: bot Slack chạy `claude -p` theo lịch, ~85% số phiên mỗi tuần (đo
  // 04/11/2026) — friction của bot không phải friction của người, để vào là dìm tín hiệu thật.
  skipProjectSubstrings: ['slack-bot-assistant'],
  // Default lookback window in days.
  lookbackDays: 7,
  // Default digest output path (consumed by the skill / Claude).
  // Derived from this script's own dir so it survives the repo being moved
  // (was hardcoded to a stale Desktop path).
  outPath: path.join(import.meta.dir, '.digest.json'),
  // Substring filter on project-dir names (empty = ALL projects).
  onlyProjectSubstring: '',
  // Caps so one analysis pass stays small. Per-session and global.
  maxSignalsPerSession: 40,
  maxSessionsInDigest: 60,
  maxQuoteChars: 220, // truncate any quoted context to this
  // A session is "high churn" if it has at least this many turns (user+assistant msgs).
  highChurnTurns: 120,
};
// ────────────────────────────────────────────────────────────────────────────────

// ── arg parsing (same lightweight style as emerge.ts) ───────────────────────────
const args = process.argv.slice(2);
function flag(name: string): string | true | undefined {
  const i = args.indexOf(`--${name}`);
  if (i === -1) return undefined;
  const next = args[i + 1];
  return next && !next.startsWith('--') ? next : true;
}
const lookbackDays = parseInt((flag('days') as string) || String(CONFIG.lookbackDays), 10);
const outPath = (flag('out') as string) || CONFIG.outPath;
const onlyProjectSubstring = (flag('only') as string) || CONFIG.onlyProjectSubstring;
const summaryMode = flag('summary') === true;

// ── secret redaction ────────────────────────────────────────────────────────────
// Never let a token / API key / password leak into the digest that an LLM then reads.
// We scrub anything that *looks* like a credential. False positives are fine — losing a
// secret into a markdown file in the vault is not.
const REDACT_PATTERNS: { re: RegExp; label: string }[] = [
  { re: /Bearer\s+[A-Za-z0-9._\-]{8,}/g, label: '[REDACTED bearer]' },
  { re: /xox[baprs]-[A-Za-z0-9-]{8,}/g, label: '[REDACTED slack-token]' },
  { re: /sk-[A-Za-z0-9_\-]{16,}/g, label: '[REDACTED api-key]' },
  { re: /AKIA[0-9A-Z]{12,}/g, label: '[REDACTED aws-key]' },
  { re: /ghp_[A-Za-z0-9]{20,}/g, label: '[REDACTED gh-token]' },
  { re: /glpat-[A-Za-z0-9_\-]{16,}/g, label: '[REDACTED gitlab-token]' },
  { re: /AIza[0-9A-Za-z_\-]{20,}/g, label: '[REDACTED google-key]' },
  { re: /ya29\.[0-9A-Za-z_\-]{20,}/g, label: '[REDACTED google-oauth]' },
  { re: /eyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{6,}/g, label: '[REDACTED jwt]' },
  { re: /-----BEGIN[^-]+PRIVATE KEY-----[\s\S]*?-----END[^-]+PRIVATE KEY-----/g, label: '[REDACTED private-key]' },
  // generic "key": "longvalue" / password=... / token=... / "token <value>" (space or = or :)
  { re: /(?:"?(?:api[_-]?key|secret|token|password|passwd|client_secret|refresh_token|bot_token|user_token|auth)"?\s*[:=]?\s*"?)[A-Za-z0-9._\-]{12,}/gi, label: '[REDACTED credential]' },
  // bare high-entropy blobs (>=32 hex chars, or >=40 base64-ish) — catches loose tokens
  // pasted without any keyword (e.g. a 64-char grafana ingest token in a prompt).
  { re: /\b[0-9a-f]{32,}\b/gi, label: '[REDACTED hex-token]' },
  { re: /\b[A-Za-z0-9_\-]{40,}\b/g, label: '[REDACTED long-token]' },
  // password passed as a CLI flag: sshpass -p 'x', mysql -p'x', -P x (short secrets too).
  { re: /(?:--password[= ]|--pass[= ]|sshpass\s+-p\s*|(?<![\w-])-p\s*)['"]?[^'"\s]{4,}['"]?/g, label: ' [REDACTED pw-flag]' },
];
function redact(s: string): string {
  let out = s;
  for (const { re, label } of REDACT_PATTERNS) out = out.replace(re, label);
  return out;
}

// ── helpers ──────────────────────────────────────────────────────────────────────
function clip(s: string, n = CONFIG.maxQuoteChars): string {
  const flat = s.replace(/\s+/g, ' ').trim();
  return flat.length > n ? flat.slice(0, n) + '…' : flat;
}

// Real user-typed turns vs. system-injected noise. The transcript packs a lot of
// machinery into "user" string messages (slash-command echoes, system reminders,
// pasted diffs for security review, local-command output). Strip those so a short
// "no, that's wrong" actually stands out.
const NOISE_PREFIXES = [
  '<command-', '<local-command', '<system-reminder', '<bash-', '<user-prompt-submit',
  '<task-notification', '<post-tool', '<persisted-context',
  'Review this change for security', 'Changed files (you may Read', 'Caveat:',
];
function isNoiseUserText(t: string): boolean {
  const s = t.trimStart();
  return NOISE_PREFIXES.some((p) => s.startsWith(p));
}

// Frustration / correction lexicon — EN + VI (diacritics required per CLAUDE.md).
// Matched against SHORT genuine user turns that arrive right after an assistant action.
const CORRECTION_PATTERNS: RegExp[] = [
  // English
  /\bno,?\s+(that'?s|thats|it'?s|this)\b/i,
  /\bthat'?s wrong\b/i, /\bnot like that\b/i, /\bnot what i\b/i,
  /\b(stop|undo|revert|wait)\b/i, /\bwrong\b/i, /\bdon'?t do that\b/i,
  /\bredo\b/i, /\btry again\b/i, /\byou (broke|messed)\b/i,
  // Vietnamese (full diacritics)
  /không phải/i, /sai rồi/i, /làm lại/i, /không đúng/i, /dừng lại/i,
  /dừng đi/i, /khoan đã/i, /sai bét/i, /không phải vậy/i, /làm sai/i,
  /undo lại/i, /quay lại/i, /bỏ đi/i, /không cần/i,
];
function looksLikeCorrection(t: string): boolean {
  if (t.length > 200) return false; // corrections are short + sharp
  return CORRECTION_PATTERNS.some((re) => re.test(t));
}

// Missing-capability mentions in assistant text.
const MISSING_CAP_PATTERNS: RegExp[] = [
  /don'?t have access/i, /no skill for/i, /can'?t access/i, /cannot access/i,
  /would need an mcp/i, /i don'?t have a (tool|skill|way)/i, /there'?s no tool/i,
  /not able to access/i, /no (tool|mcp) (for|to)/i, /không có quyền truy cập/i,
  /chưa có skill/i, /không có tool/i,
];

// Bash error classification from a tool_result string.
function classifyError(content: string): { kind: string; detail: string } | null {
  const head = content.slice(0, 400);
  if (/The user doesn'?t want to proceed|tool use was rejected/i.test(head))
    return { kind: 'user_rejected_tool', detail: 'User rejected the proposed tool use' };
  if (/Permission denied, please try again/i.test(head))
    return { kind: 'permission_denied', detail: 'Permission denied (sandbox/perm prompt)' };
  if (/File has not been read yet|File has been modified since read/i.test(head))
    return { kind: 'read_before_write', detail: clip(head, 120) };
  if (/Too many authentication failures|Disconnected from .* port 22|Received disconnect/i.test(head))
    return { kind: 'ssh_auth_fail', detail: clip(head, 120) };
  if (/Request timeout for icmp|100% packet loss/i.test(head))
    return { kind: 'network_timeout', detail: clip(head, 120) };
  const m = head.match(/Exit code (\d+)/);
  if (m) return { kind: `exit_${m[1]}`, detail: clip(head.replace(/Exit code \d+/, '').trim() || 'no stderr', 140) };
  if (/Traceback \(most recent call last\)/.test(head))
    return { kind: 'python_exception', detail: clip(head, 140) };
  if (/<tool_use_error>/.test(head))
    return { kind: 'tool_error', detail: clip(head.replace(/<\/?tool_use_error>/g, ''), 140) };
  return { kind: 'other_error', detail: clip(head, 140) };
}

// Short label for what a tool call targeted (for retry/repeat detection + readability).
function toolTarget(name: string, input: any): string {
  if (!input || typeof input !== 'object') return name;
  if (input.file_path) return `${name}:${path.basename(String(input.file_path))}`;
  if (input.command) {
    const cmd = String(input.command).trim().split(/\s+/).slice(0, 3).join(' ');
    return `${name}:${redact(clip(cmd, 60))}`;
  }
  if (input.path) return `${name}:${path.basename(String(input.path))}`;
  if (input.url) return `${name}:${redact(clip(String(input.url), 50))}`;
  if (input.query) return `${name}:${redact(clip(String(input.query), 50))}`;
  return name;
}

// ── per-session streaming parse ────────────────────────────────────────────────
type Signal = {
  type:
    | 'tool_error'
    | 'permission_denied'
    | 'user_rejected_tool'
    | 'retry_loop'
    | 'user_correction'
    | 'missing_capability'
    | 'context_compact';
  detail: string;
  quote?: string;
  count?: number;
  ts?: string;
};

type SessionDigest = {
  sessionId: string;
  project: string;
  firstTs: string | null;
  lastTs: string | null;
  durationMin: number | null;
  turns: number; // user + assistant messages
  toolCalls: number;
  errorCount: number;
  firstUserPrompt: string | null;
  highChurn: boolean;
  signals: Signal[];
};

async function parseSession(file: string, project: string): Promise<SessionDigest | null> {
  const sessionId = path.basename(file, '.jsonl');
  const rl = readline.createInterface({
    input: fs.createReadStream(file, { encoding: 'utf8' }),
    crlfDelay: Infinity,
  });

  let firstTs: string | null = null;
  let lastTs: string | null = null;
  let turns = 0;
  let toolCalls = 0;
  let firstUserPrompt: string | null = null;

  // tool_use_id -> {target, ts} so we can name a tool_result's error + detect retries.
  const toolById = new Map<string, { target: string; name: string; ts: string }>();
  // target -> total error count across the session (churn / retry-loop detection)
  const errorTotals = new Map<string, number>();
  // track whether the previous assistant turn issued a tool action
  let lastAssistantWasAction = false;

  const signals: Signal[] = [];
  let errorCount = 0;

  const pushSignal = (s: Signal) => {
    if (signals.length < CONFIG.maxSignalsPerSession) signals.push(s);
  };

  for await (const rawLine of rl) {
    const line = rawLine.trim();
    if (!line) continue;
    let obj: any;
    try {
      obj = JSON.parse(line);
    } catch {
      continue; // tolerate partial/corrupt lines
    }

    const ts: string | undefined = obj.timestamp;
    if (ts) {
      if (!firstTs) firstTs = ts;
      lastTs = ts;
    }

    const type = obj.type;

    // Context pressure: compact summaries are injected as user lines.
    if (obj.isCompactSummary === true) {
      pushSignal({ type: 'context_compact', detail: 'Session hit /compact (context pressure)', ts });
      continue;
    }

    if (type === 'assistant') {
      turns++;
      const content = obj.message?.content;
      if (!Array.isArray(content)) continue;
      let sawAction = false;
      for (const block of content) {
        if (block?.type === 'tool_use') {
          toolCalls++;
          sawAction = true;
          const target = toolTarget(block.name, block.input);
          if (block.id) toolById.set(block.id, { target, name: block.name, ts: ts || '' });
        } else if (block?.type === 'text' && typeof block.text === 'string') {
          const txt = block.text;
          if (MISSING_CAP_PATTERNS.some((re) => re.test(txt))) {
            pushSignal({
              type: 'missing_capability',
              detail: 'Assistant flagged a missing tool/skill/access',
              quote: redact(clip(txt)),
              ts,
            });
          }
        }
      }
      lastAssistantWasAction = sawAction;
      continue;
    }

    if (type === 'user') {
      const content = obj.message?.content;

      // (a) genuine typed string turn → check for correction/frustration
      if (typeof content === 'string') {
        turns++;
        if (!isNoiseUserText(content)) {
          if (firstUserPrompt === null && content.trim().length > 0) {
            firstUserPrompt = redact(clip(content, 160));
          }
          if (lastAssistantWasAction && looksLikeCorrection(content)) {
            pushSignal({
              type: 'user_correction',
              detail: 'User pushed back right after an assistant action',
              quote: redact(clip(content)),
              ts,
            });
          }
        }
        lastAssistantWasAction = false;
        continue;
      }

      // (b) array content → tool_result blocks (errors / rejections / retries)
      if (Array.isArray(content)) {
        for (const block of content) {
          if (block?.type !== 'tool_result') continue;
          const isErr = block.is_error === true;
          const linked = block.tool_use_id ? toolById.get(block.tool_use_id) : undefined;
          const target = linked?.target || 'unknown';

          if (isErr) {
            errorCount++;
            const raw =
              typeof block.content === 'string'
                ? block.content
                : Array.isArray(block.content)
                  ? block.content.map((c: any) => (typeof c?.text === 'string' ? c.text : '')).join(' ')
                  : JSON.stringify(block.content ?? '');
            const cls = classifyError(raw);
            if (cls) {
              // retry-loop detection: same target erroring repeatedly
              errorTotals.set(target, (errorTotals.get(target) || 0) + 1);

              if (cls.kind === 'permission_denied') {
                pushSignal({ type: 'permission_denied', detail: `Permission denied on ${target}`, quote: redact(cls.detail), ts });
              } else if (cls.kind === 'user_rejected_tool') {
                pushSignal({ type: 'user_rejected_tool', detail: `User rejected ${target}`, ts });
              } else {
                pushSignal({
                  type: 'tool_error',
                  detail: `${cls.kind} on ${target}`,
                  quote: redact(cls.detail),
                  ts,
                });
              }
            }
          }
        }
        continue;
      }
    }
    // other line types (system, ai-title, mode, file-history-snapshot, bridge-session,
    // last-prompt, attachment, permission-mode) carry no friction signal → skip.
  }

  // Retry loop / churn: any target that errored >= 3 times across the session is one strong signal.
  for (const [target, total] of errorTotals) {
    if (total >= 3) {
      pushSignal({
        type: "retry_loop",
        detail: `Repeated failures on ${target}`,
        count: total,
      });
    }
  }

  // Empty / trivial sessions: skip unless they carry a signal.
  if (turns === 0 && signals.length === 0) return null;

  const durationMin =
    firstTs && lastTs
      ? Math.round((new Date(lastTs).getTime() - new Date(firstTs).getTime()) / 60000)
      : null;

  return {
    sessionId,
    project,
    firstTs,
    lastTs,
    durationMin,
    turns,
    toolCalls,
    errorCount,
    firstUserPrompt,
    highChurn: turns >= CONFIG.highChurnTurns,
    signals,
  };
}

// ── project dir name → human-readable project ────────────────────────────────────
// Claude Code encodes the cwd with dashes, e.g. "-Users-me-Desktop-my-brain".
function prettyProject(dirName: string): string {
  const parts = dirName.replace(/^-/, '').split('-');
  // last 2 segments are usually the project
  return parts.slice(-2).join('-') || dirName;
}

// ── main ──────────────────────────────────────────────────────────────────────────
async function main() {
  const cutoff = Date.now() - lookbackDays * 86400 * 1000;

  if (CONFIG.projectsRoots.length === 0) {
    console.error(`no projects root found (checked ~/.claude/projects and Orca profiles)`);
    process.exit(1);
  }

  const projectDirs = CONFIG.projectsRoots.flatMap((root) =>
    fs
      .readdirSync(root, { withFileTypes: true })
      .filter((d) => d.isDirectory())
      .map((d) => ({ root, name: d.name })),
  ).filter(({ name: n }) =>
    (!onlyProjectSubstring || n.includes(onlyProjectSubstring)) &&
    (onlyProjectSubstring || !CONFIG.skipProjectSubstrings.some((s) => n.includes(s))),
  );

  // Collect candidate files (mtime within window) across all selected project dirs.
  const candidates: { file: string; project: string; mtime: number }[] = [];
  for (const { root, name: dir } of projectDirs) {
    const full = path.join(root, dir);
    let files: string[] = [];
    try {
      files = fs.readdirSync(full).filter((f) => f.endsWith('.jsonl'));
    } catch {
      continue;
    }
    for (const f of files) {
      const fp = path.join(full, f);
      let st: fs.Stats;
      try {
        st = fs.statSync(fp);
      } catch {
        continue;
      }
      if (st.mtimeMs >= cutoff) {
        candidates.push({ file: fp, project: prettyProject(dir), mtime: st.mtimeMs });
      }
    }
  }
  // newest first
  candidates.sort((a, b) => b.mtime - a.mtime);

  const sessions: SessionDigest[] = [];
  for (const c of candidates) {
    const sd = await parseSession(c.file, c.project);
    if (sd) sessions.push(sd);
  }

  // Rank sessions by how much friction they carry, keep the top N for the digest.
  const friction = (s: SessionDigest) =>
    s.signals.length * 2 + s.errorCount + (s.highChurn ? 5 : 0);
  sessions.sort((a, b) => friction(b) - friction(a));
  const kept = sessions.slice(0, CONFIG.maxSessionsInDigest);

  // Aggregate signal-type tallies across everything (good top-line for the report).
  const tally: Record<string, number> = {};
  for (const s of sessions) for (const sig of s.signals) tally[sig.type] = (tally[sig.type] || 0) + 1;

  const digest = {
    generatedAt: new Date().toISOString(),
    window: {
      lookbackDays,
      from: new Date(cutoff).toISOString(),
      to: new Date().toISOString(),
    },
    config: {
      projectsRoots: CONFIG.projectsRoots,
      onlyProjectSubstring: onlyProjectSubstring || '(all)',
      skipProjectSubstrings: onlyProjectSubstring ? [] : CONFIG.skipProjectSubstrings,
    },
    counts: {
      projectDirsScanned: projectDirs.length,
      filesInWindow: candidates.length,
      sessionsWithSignal: sessions.filter((s) => s.signals.length > 0).length,
      sessionsAnalyzed: sessions.length,
      sessionsInDigest: kept.length,
      totalErrors: sessions.reduce((n, s) => n + s.errorCount, 0),
      highChurnSessions: sessions.filter((s) => s.highChurn).length,
    },
    signalTally: tally,
    sessions: kept.map((s) => ({
      sessionId: s.sessionId,
      project: s.project,
      when: s.firstTs,
      durationMin: s.durationMin,
      turns: s.turns,
      toolCalls: s.toolCalls,
      errorCount: s.errorCount,
      highChurn: s.highChurn,
      firstUserPrompt: s.firstUserPrompt,
      signals: s.signals,
    })),
  };

  // Always write the JSON digest (this is what Claude reads).
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  fs.writeFileSync(outPath, JSON.stringify(digest, null, 2), 'utf8');

  if (summaryMode) {
    const L: string[] = [];
    L.push(`harness-retro digest — ${digest.generatedAt}`);
    L.push(`window: last ${lookbackDays}d  | projects: ${digest.config.onlyProjectSubstring}`);
    L.push('');
    L.push(`files in window:        ${digest.counts.filesInWindow}`);
    L.push(`sessions analyzed:      ${digest.counts.sessionsAnalyzed}`);
    L.push(`sessions w/ signal:     ${digest.counts.sessionsWithSignal}`);
    L.push(`total tool errors:      ${digest.counts.totalErrors}`);
    L.push(`high-churn sessions:    ${digest.counts.highChurnSessions}`);
    L.push('');
    L.push('signal tally:');
    for (const [k, v] of Object.entries(tally).sort((a, b) => b[1] - a[1]))
      L.push(`  ${k.padEnd(20)} ${v}`);
    L.push('');
    L.push(`→ digest written: ${outPath} (${(fs.statSync(outPath).size / 1024).toFixed(1)} KB)`);
    console.log(L.join('\n'));
  } else {
    console.log(
      JSON.stringify(
        { ok: true, outPath, counts: digest.counts, signalTally: tally },
        null,
        2,
      ),
    );
  }
}

main().catch((e) => {
  console.error('harness-retro parse error:', e);
  process.exit(1);
});
