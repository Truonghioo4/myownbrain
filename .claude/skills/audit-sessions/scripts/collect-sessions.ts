#!/usr/bin/env bun
/**
 * collect-sessions.ts — Gom session files của 7 ngày qua từ 3 nguồn (Claude Code ceo-brain,
 * Codex CLI, Cursor) ra manifest JSON tạm. Manifest dùng cho scan-leaks.ts và subagent
 * behavior analysis.
 *
 * Output: /tmp/audit-sessions-manifest-<YYYY-MM-DD>.json
 */

import { readdir, stat, readFile } from "node:fs/promises";
import { homedir } from "node:os";
import { join } from "node:path";

const HOME = homedir();
const NOW = Date.now();
const WINDOW_MS = 7 * 24 * 60 * 60 * 1000;
const CUTOFF = NOW - WINDOW_MS;
const TODAY = new Date().toISOString().slice(0, 10);

type FileEntry = {
  path: string;
  mtime: string;
  size: number;
  source: "claude-code" | "codex" | "cursor";
  turns: number;
  sample_user_turns: string[]; // first 200 chars each, max 5 turns
  sample_recent: string[];     // first 200 chars each, max 3 most recent
};

async function walk(dir: string, depth = 0, maxDepth = 4): Promise<string[]> {
  if (depth > maxDepth) return [];
  let out: string[] = [];
  try {
    const entries = await readdir(dir, { withFileTypes: true });
    for (const e of entries) {
      const full = join(dir, e.name);
      if (e.isDirectory()) {
        out = out.concat(await walk(full, depth + 1, maxDepth));
      } else if (e.isFile()) {
        out.push(full);
      }
    }
  } catch {
    // ignore unreadable dirs
  }
  return out;
}

async function recent(files: string[]): Promise<{ path: string; mtime: number; size: number }[]> {
  const out: { path: string; mtime: number; size: number }[] = [];
  for (const f of files) {
    try {
      const s = await stat(f);
      if (s.mtimeMs >= CUTOFF) out.push({ path: f, mtime: s.mtimeMs, size: s.size });
    } catch {}
  }
  return out;
}

function snippet(s: string, n = 200): string {
  if (!s) return "";
  const trimmed = s.replace(/\s+/g, " ").trim();
  return trimmed.length > n ? trimmed.slice(0, n) + "…" : trimmed;
}

async function parseClaudeJsonl(path: string): Promise<{ turns: number; user_samples: string[]; recent_samples: string[] }> {
  try {
    const raw = await readFile(path, "utf8");
    const lines = raw.split("\n").filter(Boolean);
    const userTurns: string[] = [];
    const allTurns: { role: string; text: string }[] = [];
    for (const ln of lines) {
      try {
        const obj = JSON.parse(ln);
        // Claude Code jsonl shape varies; try common fields
        const role = obj.type === "user" || obj.role === "user" ? "user"
                   : obj.type === "assistant" || obj.role === "assistant" ? "assistant"
                   : null;
        if (!role) continue;
        let text = "";
        if (typeof obj.message?.content === "string") text = obj.message.content;
        else if (Array.isArray(obj.message?.content)) {
          text = obj.message.content
            .filter((c: any) => c.type === "text")
            .map((c: any) => c.text)
            .join(" ");
        } else if (typeof obj.text === "string") text = obj.text;
        if (text) allTurns.push({ role, text });
        if (role === "user" && userTurns.length < 5 && text) userTurns.push(snippet(text));
      } catch {}
    }
    const recent = allTurns.slice(-3).map(t => snippet(`[${t.role}] ${t.text}`));
    return { turns: allTurns.length, user_samples: userTurns, recent_samples: recent };
  } catch {
    return { turns: 0, user_samples: [], recent_samples: [] };
  }
}

async function parseCodexJsonl(path: string): Promise<{ turns: number; user_samples: string[]; recent_samples: string[] }> {
  // Codex rollout shape: {type:"event_msg", payload:{type:"user_message"|"agent_message", message:"..."}}
  try {
    const raw = await readFile(path, "utf8");
    const lines = raw.split("\n").filter(Boolean);
    const userTurns: string[] = [];
    const allTurns: { role: string; text: string }[] = [];
    for (const ln of lines) {
      try {
        const obj = JSON.parse(ln);
        const p = obj.payload;
        if (!p) continue;
        let role: string | null = null;
        let text = "";
        if (p.type === "user_message" && typeof p.message === "string") {
          role = "user"; text = p.message;
        } else if (p.type === "agent_message" && typeof p.message === "string") {
          role = "assistant"; text = p.message;
        } else if (p.type === "message" && Array.isArray(p.content)) {
          role = p.role || null;
          text = p.content.map((c: any) => c.text || "").join(" ");
        }
        if (role && text) allTurns.push({ role, text });
        if (role === "user" && userTurns.length < 5 && text) userTurns.push(snippet(text));
      } catch {}
    }
    const recent = allTurns.slice(-3).map(t => snippet(`[${t.role}] ${t.text}`));
    return { turns: allTurns.length, user_samples: userTurns, recent_samples: recent };
  } catch {
    return { turns: 0, user_samples: [], recent_samples: [] };
  }
}

async function parseCursor(path: string): Promise<{ turns: number; user_samples: string[]; recent_samples: string[] }> {
  // Cursor workspaceStorage chat files (best-effort). Skip binary, grep text only.
  try {
    const buf = await readFile(path);
    if (buf.length > 5 * 1024 * 1024) return { turns: 0, user_samples: [], recent_samples: [] };
    const txt = buf.toString("utf8");
    // crude: pull strings that look like user prompts
    const matches = txt.match(/"text"\s*:\s*"([^"]{20,500})"/g) || [];
    const samples = matches.slice(0, 5).map(m => snippet(m.replace(/"text"\s*:\s*"/, "").replace(/"$/, "")));
    return { turns: matches.length, user_samples: samples, recent_samples: samples.slice(-3) };
  } catch {
    return { turns: 0, user_samples: [], recent_samples: [] };
  }
}

// MyOwnBrain: bản chuẩn chỉ quét một project của chủ brain. Máy này chạy Claude Code qua Orca —
// mỗi profile có home riêng (CLAUDE_CONFIG_DIR), Codex cũng vậy (CODEX_HOME) — nên transcript
// nằm rải ở nhiều gốc. Quét mọi gốc, mọi project.
async function subdirs(dir: string, suffix: string): Promise<string[]> {
  try {
    return (await readdir(dir, { withFileTypes: true }))
      .filter((e) => e.isDirectory())
      .map((e) => join(dir, e.name, suffix));
  } catch {
    return [];
  }
}

async function main() {
  const ORCA = join(HOME, "Library/Application Support/orca");
  const claudeDirs = [join(HOME, ".claude/projects"), ...(await subdirs(join(ORCA, "claude-profiles"), "home/projects"))];
  const codexDirs = [join(HOME, ".codex/sessions"), ...(await subdirs(join(ORCA, "codex-accounts"), "home/sessions"))];
  const sources: { dir: string; tag: FileEntry["source"]; ext?: string; parser: (p: string) => Promise<any> }[] = [
    ...claudeDirs.map((dir) => ({ dir, tag: "claude-code" as const, ext: ".jsonl", parser: parseClaudeJsonl })),
    ...codexDirs.map((dir) => ({ dir, tag: "codex" as const, ext: ".jsonl", parser: parseCodexJsonl })),
    {
      dir: join(HOME, "Library/Application Support/Cursor/User/workspaceStorage"),
      tag: "cursor",
      parser: parseCursor,
    },
  ];

  const entries: FileEntry[] = [];
  let totalChars = 0;

  for (const src of sources) {
    const all = await walk(src.dir);
    const filtered = src.ext ? all.filter(p => p.endsWith(src.ext!)) : all.filter(p => /chat|conversation/i.test(p));
    const fresh = await recent(filtered);
    for (const f of fresh) {
      const parsed = await src.parser(f.path);
      if (parsed.turns === 0) continue;
      entries.push({
        path: f.path,
        mtime: new Date(f.mtime).toISOString(),
        size: f.size,
        source: src.tag,
        turns: parsed.turns,
        sample_user_turns: parsed.user_samples,
        sample_recent: parsed.recent_samples,
      });
      totalChars += f.size;
    }
  }

  entries.sort((a, b) => b.mtime.localeCompare(a.mtime));

  const manifest = {
    generated_at: new Date().toISOString(),
    window_days: 7,
    cutoff_iso: new Date(CUTOFF).toISOString(),
    total_files: entries.length,
    total_bytes: totalChars,
    by_source: {
      "claude-code": entries.filter(e => e.source === "claude-code").length,
      codex: entries.filter(e => e.source === "codex").length,
      cursor: entries.filter(e => e.source === "cursor").length,
    },
    files: entries,
  };

  const outPath = `/tmp/audit-sessions-manifest-${TODAY}.json`;
  await Bun.write(outPath, JSON.stringify(manifest, null, 2));
  console.log(JSON.stringify({
    manifest: outPath,
    files: entries.length,
    by_source: manifest.by_source,
    total_mb: (totalChars / 1024 / 1024).toFixed(1),
  }, null, 2));
}

main().catch(e => { console.error(e); process.exit(1); });
