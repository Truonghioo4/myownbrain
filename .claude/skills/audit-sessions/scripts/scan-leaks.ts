#!/usr/bin/env bun
/**
 * scan-leaks.ts — Regex scan toàn bộ session files trong manifest tìm credential leak.
 * Deterministic, fast, không gọi LLM. Mask 80% giá trị token — chỉ giữ prefix để chủ brain
 * biết key gì, không đủ để abuse.
 *
 * Usage: bun scan-leaks.ts /tmp/audit-sessions-manifest-<date>.json
 * Output: /tmp/audit-sessions-leaks-<date>.json
 */

import { readFile } from "node:fs/promises";

type Pattern = {
  name: string;
  re: RegExp;
  severity: "P0" | "P1" | "P2";
  // how many leading chars to keep when masking
  keep: number;
};

const PATTERNS: Pattern[] = [
  { name: "slack_token",          re: /xox[abprs]-[A-Za-z0-9-]{10,}/g,                          severity: "P0", keep: 8 },
  { name: "slack_refresh_token",  re: /xoxe(?:\.xoxp|-)[A-Za-z0-9-]{20,}/g,                     severity: "P0", keep: 8 },
  { name: "aws_access_key",       re: /\b(AKIA|ASIA)[0-9A-Z]{16}\b/g,                           severity: "P0", keep: 8 },
  { name: "aws_secret_key",       re: /(?<=aws[_-]?secret[^=:]{0,20}[=:]\s*["']?)[A-Za-z0-9/+]{40}/gi, severity: "P0", keep: 4 },
  { name: "google_api_key",       re: /\bAIza[0-9A-Za-z_\-]{35}\b/g,                            severity: "P0", keep: 8 },
  { name: "google_oauth_secret",  re: /\bGOCSPX-[A-Za-z0-9_\-]{20,}/g,                          severity: "P0", keep: 10 },
  { name: "anthropic_key",        re: /\bsk-ant-[A-Za-z0-9_\-]{20,}/g,                          severity: "P0", keep: 10 },
  { name: "openai_key",           re: /\bsk-(?:proj-)?[A-Za-z0-9_\-]{20,}/g,                    severity: "P0", keep: 10 },
  { name: "stripe_secret",        re: /\bsk_(?:test|live)_[A-Za-z0-9]{20,}/g,                   severity: "P0", keep: 10 },
  { name: "github_pat",           re: /\b(?:ghp|gho|ghs|ghu|ghr)_[A-Za-z0-9]{30,}/g,            severity: "P0", keep: 6 },
  { name: "github_fine_grained",  re: /\bgithub_pat_[A-Za-z0-9_]{22,}/g,                        severity: "P0", keep: 14 },
  { name: "gitlab_pat",           re: /\bglpat-[A-Za-z0-9_\-]{20,}/g,                           severity: "P0", keep: 10 },
  { name: "agt_key",        re: /\bagt_[A-Za-z0-9_\-]{20,}/g,                             severity: "P0", keep: 8 },
  { name: "private_key_block",    re: /-----BEGIN (?:RSA |EC |OPENSSH |PGP )?PRIVATE KEY-----/g, severity: "P0", keep: 30 },
  { name: "jwt",                  re: /\beyJ[A-Za-z0-9_\-]{10,}\.eyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}/g, severity: "P1", keep: 12 },
  { name: "cloudflare_api_token", re: /\b[A-Za-z0-9_\-]{40}(?=[^A-Za-z0-9_\-]|$)(?=.{0,80}(?:cloudflare|cf_api))/gis, severity: "P1", keep: 8 },
  { name: "impact_token",         re: /\bIRkxQ[A-Za-z0-9_\-]{20,}/g,                            severity: "P1", keep: 8 },
  { name: "firebase_private_key", re: /"private_key"\s*:\s*"-----BEGIN/g,                       severity: "P0", keep: 20 },
  { name: "high_entropy_secret",  re: /(?<=(?:secret|password|token|api[_-]?key)["']?\s*[=:]\s*["'])[A-Za-z0-9+/=_\-]{32,}/gi, severity: "P1", keep: 4 },
];

function mask(value: string, keep: number): string {
  if (value.length <= keep + 4) return value.slice(0, Math.min(keep, 3)) + "…";
  return value.slice(0, keep) + `…[REDACTED ${value.length - keep} chars]…`;
}

function findLine(content: string, idx: number): number {
  return content.slice(0, idx).split("\n").length;
}

async function scanFile(path: string): Promise<{ pattern_name: string; severity: string; line: number; snippet_redacted: string }[]> {
  let content: string;
  try {
    const buf = await readFile(path);
    if (buf.length > 50 * 1024 * 1024) return []; // skip >50MB
    content = buf.toString("utf8");
  } catch {
    return [];
  }
  const findings: { pattern_name: string; severity: string; line: number; snippet_redacted: string }[] = [];
  for (const p of PATTERNS) {
    let m: RegExpExecArray | null;
    p.re.lastIndex = 0;
    while ((m = p.re.exec(content)) !== null) {
      const matched = m[0];
      const line = findLine(content, m.index);
      const masked = mask(matched, p.keep);
      // Get small surrounding context, with the secret already masked
      const ctxStart = Math.max(0, m.index - 40);
      const ctxEnd = Math.min(content.length, m.index + matched.length + 40);
      let ctx = content.slice(ctxStart, ctxEnd).replace(/\s+/g, " ");
      ctx = ctx.split(matched).join(masked);
      findings.push({
        pattern_name: p.name,
        severity: p.severity,
        line,
        snippet_redacted: ctx.length > 200 ? ctx.slice(0, 200) + "…" : ctx,
      });
      if (findings.length > 200) break; // cap per file
    }
  }
  return findings;
}

async function main() {
  const manifestPath = process.argv[2];
  if (!manifestPath) {
    console.error("Usage: bun scan-leaks.ts <manifest-path>");
    process.exit(2);
  }
  const manifest = JSON.parse(await readFile(manifestPath, "utf8"));
  const results: any[] = [];
  let totalFindings = 0;
  let p0 = 0, p1 = 0, p2 = 0;

  for (const f of manifest.files) {
    const findings = await scanFile(f.path);
    if (findings.length === 0) continue;
    for (const fi of findings) {
      totalFindings++;
      if (fi.severity === "P0") p0++;
      else if (fi.severity === "P1") p1++;
      else p2++;
    }
    results.push({
      file: f.path,
      source: f.source,
      mtime: f.mtime,
      findings,
    });
  }

  const date = new Date().toISOString().slice(0, 10);
  const outPath = `/tmp/audit-sessions-leaks-${date}.json`;
  const summary = {
    generated_at: new Date().toISOString(),
    manifest: manifestPath,
    files_scanned: manifest.files.length,
    files_with_findings: results.length,
    total_findings: totalFindings,
    by_severity: { P0: p0, P1: p1, P2: p2 },
    pattern_counts: PATTERNS.reduce((acc, p) => {
      acc[p.name] = results.reduce((s, r) => s + r.findings.filter((fi: any) => fi.pattern_name === p.name).length, 0);
      return acc;
    }, {} as Record<string, number>),
    results,
  };
  await Bun.write(outPath, JSON.stringify(summary, null, 2));
  console.log(JSON.stringify({
    leaks_file: outPath,
    files_scanned: manifest.files.length,
    files_with_findings: results.length,
    total_findings: totalFindings,
    by_severity: summary.by_severity,
  }, null, 2));
}

main().catch(e => { console.error(e); process.exit(1); });
