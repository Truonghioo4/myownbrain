---
name: audit-sessions
description: Weekly audit toàn bộ Claude Code / Codex / Cursor sessions 7 ngày qua. Scan key leak (regex), spawn subagent phân tích coding/decision/communication/workflow patterns. Output 3 nơi — 50-learning/audits/ (sanitized, commit OK), private/audits/ (full với leak details), Slack self-DM. Use when the user says "audit sessions", "/audit-sessions", "kiểm tra session", or weekly Sunday 20:00 via launchd.
---

# /audit-sessions — Weekly session audit

Audit toàn bộ Claude Code / Codex / Cursor sessions 7 ngày qua tìm:
1. **Key/credential leak** — regex scan (Slack, AWS, Google, Anthropic, OpenAI, Stripe, GitHub, JWT, private keys, v.v.)
2. **Coding patterns** — bug lặp, over-engineering, skip test
3. **Decision-making patterns** — rabbit hole, premise sai, không clarify trước khi làm
4. **Communication với agent** — prompt mơ hồ, thiếu context, dùng skill sai
5. **Workflow/productivity** — skill nào dùng nhiều/ít, peak hour, automation gap

## Scope

Scan 3 nguồn (last 7 days mtime) — MyOwnBrain: mọi project, mọi home của máy này:
- Claude Code: `~/.claude/projects/` và `~/Library/Application Support/orca/claude-profiles/*/home/projects/`
- Codex: `~/.codex/sessions/` và `~/Library/Application Support/orca/codex-accounts/*/home/sessions/`
- `~/Library/Application Support/Cursor/User/workspaceStorage/*/chat*` (best-effort)

## Outputs

| Đích | Nội dung | Commit? |
|---|---|---|
| `50-learning/audits/YYYY-MM-DD-session-audit.md` | Sanitized report (no secrets) — strengths, weaknesses, workflow insights | YES |
| `private/audits/YYYY-MM-DD-session-audit-FULL.md` | Full report gồm leak details (file path + line + matched pattern, KHÔNG ghi giá trị token) | NO (gitignored) |
| Self-DM Slack của anh (`slack.user_id` trong `private/keys.json`) | Tóm tắt 5 dòng + link 2 file trên — **trình anh duyệt trước khi gửi** (cổng của skill `brain-slack` — MyOwnBrain: đổi tên từ `slack-team4` ngày 13/11/2026) | — |

Leak handling: **chỉ report + flag P0**. Không auto-redact, không auto-rotate. Anh tự rotate (skill `secrets` §Nếu lỡ để lộ).

## Steps

1. **Collect** — Bun script gom file list 7 ngày, trích turn user/assistant gần nhất ra manifest JSON tạm:
   ```bash
   bun .claude/skills/audit-sessions/scripts/collect-sessions.ts
   ```
   Output: `/tmp/audit-sessions-manifest-<date>.json` với fields `{ files: [{path, mtime, source, turns: number, sample: [...] }], total_chars: number }`

2. **Scan leak** — regex scan deterministic, không dùng LLM (nhanh, không miss):
   ```bash
   bun .claude/skills/audit-sessions/scripts/scan-leaks.ts /tmp/audit-sessions-manifest-<date>.json
   ```
   Output: `/tmp/audit-sessions-leaks-<date>.json` với `{ findings: [{ file, line, pattern_name, severity, snippet_redacted }] }`. Snippet phải mask 80% giá trị (giữ prefix 4 char + `…[REDACTED]…`).

3. **Spawn subagent** behavior analysis — main agent gọi `Agent` tool (subagent_type=general-purpose, model=sonnet) với prompt:
   - Đọc manifest path
   - Sample 30-50 turn ngẫu nhiên + 10 turn gần nhất
   - Trả về JSON structured: `{ strengths: [{point, evidence}], weaknesses: [{point, evidence, impact}], coding_patterns: [...], decision_patterns: [...], comm_patterns: [...], workflow_insights: [...], top_3_actions_next_week: [...] }`
   - Quota: report ngắn gọn, mỗi bullet 1-2 dòng, evidence 1 file path + 1 short quote

4. **Compose 2 reports**:
   - `50-learning/audits/YYYY-MM-DD-session-audit.md` — markdown sạch, gồm strengths/weaknesses/patterns/actions. KHÔNG có leak details, KHÔNG có file path private/.
   - `private/audits/YYYY-MM-DD-session-audit-FULL.md` — same content + section "🔴 LEAK FINDINGS" liệt kê từng finding (file, line, pattern, severity). Cuối file: rotation checklist.

5. **Self-DM Slack của anh** — soạn tóm tắt dưới đây, **trình anh duyệt**, gật rồi mới gửi bằng
   `bun .claude/skills/audit-sessions/scripts/notify-slack.ts -` (token và user id lấy qua `get-keys`).
   Chạy headless không có người duyệt thì **bỏ qua bước này**, chỉ ghi 2 file report:
   ```
   🔍 Weekly session audit (YYYY-MM-DD)
   • Leak P0: <count> | Files scanned: <n> | Total turns: <n>
   • Top strength: <1 dòng>
   • Top weakness: <1 dòng>
   • Action tuần tới: <1 dòng>
   📄 Full: private/audits/...md  ·  Sanitized: 50-learning/audits/...md
   ```

## Cron weekly

Chạy mỗi Chủ nhật 20:00 qua launchd:
```bash
# Install (1 lần)
sed "s|__HOME__|$HOME|g" .claude/skills/audit-sessions/launchd/com.mybrain.audit-sessions.plist > ~/Library/LaunchAgents/com.mybrain.audit-sessions.plist
launchctl load ~/Library/LaunchAgents/com.mybrain.audit-sessions.plist

# Verify
launchctl list | grep audit-sessions
```

Plist gọi `run-audit.sh` (Bun + ulimit wrapper) → wrapper invoke `claude -p "/audit-sessions"` headless mode → skill chạy đầy đủ pipeline.

## Privacy & safety

- Manifest tạm trong `/tmp/` — xoá sau khi audit xong
- KHÔNG bao giờ log giá trị thật của token trong console, `private/`, hoặc Slack
- Leak snippet luôn redact 80% → giữ prefix `xoxb-1234…` đủ để chủ brain biết key gì, không đủ để abuse
- `private/audits/` đã gitignored (verify trong `.gitignore`)

## Triggers

- `/audit-sessions` — manual run
- "audit sessions" / "kiểm tra session" / "weekly audit" — natural language
- launchd timer mỗi Chủ nhật 20:00 — automated
