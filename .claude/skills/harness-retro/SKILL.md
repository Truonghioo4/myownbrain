---
name: harness-retro
description: Weekly self-improvement loop — đọc transcript Claude Code sessions của chủ brain (JSONL), tìm chỗ agent/chủ brain vướng (lỗi tool, permission denial, retry loop, chủ brain sửa lưng, churn, thiếu capability), rồi đề xuất 1-3 fix cụ thể (skill mới / sửa CLAUDE.md / thêm MCP / allowlist permission) để harness tự thông minh lên mỗi tuần. Use when the user says "harness retro", "harness-retro", "weekly retro", "tự cải tiến", "/harness-retro", or scheduled (launchd Sunday 18:00).
---

# harness-retro — The system improving itself

Layer 4 của [the-loop](../../../30-projects/the-loop/BRIEF.md): *"Your agent reviews its own session logs on a schedule, finds where you struggled, asks what skill or MCP would have made this 10x faster, and builds it. Treat every session as gold."*

Đây là vòng lặp tự cải tiến harness. Mỗi tuần nó đọc lại chính các session Claude Code của chủ brain, tìm friction, và đề xuất fix. Đối tượng tối ưu **không phải** output công việc — mà là *cái harness chủ brain dùng để chạy cả công ty*.

## Kiến trúc 2 phase (giống emerge / slack-digest)

Raw JSONL quá noisy + quá to để AI đọc trực tiếp (file lên tới 2MB+). Nên:

### Phase 1 — Deterministic preprocess (Bun script)

```bash
bun .claude/skills/harness-retro/parse-transcripts.ts --days 7 --summary
```

Script `parse-transcripts.ts`:
- **Stream** từng dòng JSONL (không bao giờ load cả file vào RAM — cap signal/session).
- **Strip noise**: tool output dumps, base64, file-read content, system reminders, slash-command echoes.
- **Redact secrets**: scrub mọi thứ trông giống token/API key/password/Bearer/JWT/hex-blob trước khi ghi digest (không để credential lọt vào file markdown trong vault).
- **Keep friction signals** (detect bằng rule, không phải AI):
  - `tool_error` — tool call báo lỗi (`is_error: true`): exit code, SSH fail, file-not-read, python exception…
  - `permission_denied` — "Permission denied, please try again"
  - `user_rejected_tool` — "The user doesn't want to proceed… tool use was rejected"
  - `retry_loop` — cùng 1 target lỗi ≥3 lần trong session (churn thật)
  - `user_correction` — chủ brain phản hồi ngắn ngay sau action: EN ("no", "wrong", "stop", "undo") + VI ("không phải", "sai rồi", "làm lại", "không đúng", "dừng lại")
  - `missing_capability` — assistant tự nói "I don't have access / no skill for / would need an MCP / chưa có skill"
  - `context_compact` — session dính `/compact` (context pressure)
  - high-churn session: ≥120 turns trên 1 topic
- Ghi **digest gọn** ra `.digest.json` (JSON): per-session = project, thời lượng/turn count, signals kèm quote ngắn. Đủ nhỏ cho 1 lượt phân tích (vài chục KB cho 1 tuần).

Output mặc định: `.claude/skills/harness-retro/.digest.json` (gitignored — chứa snippet session).

### Phase 2 — Retro analysis (Claude/Opus reads digest → report)

Claude đọc `.digest.json`, KHÔNG đọc raw JSONL. Phân tích và viết report ra:

```
50-learning/harness-retro/YYYY-WW.md
```

(`YYYY-WW` = ISO year-week, vd `2026-W24`. Tạo dir nếu chưa có.)

## Steps cho Claude

1. **Run parser**:
   ```bash
   bun .claude/skills/harness-retro/parse-transcripts.ts --days 7
   ```
   (nếu cửa sổ 7 ngày ra ít signal → thử `--days 14` để có đủ data cho report đầu tiên; ghi rõ window thực tế trong report.)

2. **Đọc digest**: `Read .claude/skills/harness-retro/.digest.json`. Đọc `signalTally` + `sessions[].signals`.

3. **Phân tích & rank friction**: gom signal trùng nhau thành "friction point". Cho mỗi friction point ước lượng turns/thời gian mất (đếm từ session turns + errorCount + retry count). Rank theo (tần suất × thời gian mất).

4. **Sinh report** theo template dưới → `Write 50-learning/harness-retro/YYYY-WW.md`.

5. **Slack ping** — MyOwnBrain: **mặc định TẮT**. Chỉ gửi khi anh bảo; khi đó trình bản tóm tắt,
   anh gật rồi gửi vào self-DM bằng `bun .claude/skills/audit-sessions/scripts/notify-slack.ts -`.
   Mục "Slack ping" bên dưới là cách của bản chuẩn (DM qua bot Slack) — **không dùng ở đây**.

6. **Trả anh**: in tóm tắt + path report. Đề xuất đụng `memory/` hay `.claude/rules/` vẫn đi qua cổng
   `[CHỜ DUYỆT]` của skill `memory` — retro chỉ đề xuất, không tự ghi.

## Report template

```markdown
# Harness Retro — {YYYY-WW}

> Window: {from} → {to} ({N} ngày) · Sessions analyzed: {X} · Sessions with friction: {Y} · Total tool errors: {Z}

## Top friction points

### 1. {Tên friction} — ~{turns} turns / ~{phút} phút mất
- **Tín hiệu:** {loại signal} ×{count}, ở {N} session
- **Quote:** "{1 dòng quote thật từ digest}"
- **Root cause:** {1-2 câu — tại sao điều này xảy ra}

### 2. ...
### 3. ...

## Đề xuất (1-3 fix actionable)

### Proposal 1 — {NEW SKILL | CLAUDE.md EDIT | ADD MCP | ALLOWLIST PERMISSION}: {tên}
- **Gỡ friction nào:** {tie về friction point # ở trên}
- **Là gì:** {spec cụ thể}
  - Nếu skill mới: `name`, mô tả 1 dòng, làm gì, trigger.
  - Nếu sửa CLAUDE.md: **exact text** để paste, vào section nào.
  - Nếu thêm MCP: tên server + lý do + tool nào.
  - Nếu allowlist: dòng `permissions.allow` chính xác cho `.claude/settings.json`.
- **Tác động ước lượng:** {bao nhiêu lần/tuần, bao nhiêu turn tiết kiệm}

### Proposal 2 ...

## What got smarter this week

{1 đoạn: tuần này harness học được gì, fix nào nên làm trước, vì sao nó compound.}
```

## Slack ping

> **MyOwnBrain: không dùng mục này** — giữ lại làm tham chiếu bản chuẩn. Gửi thì theo bước 5 ở trên.

Mặc định **ON** (tắt bằng cách bỏ qua bước này khi chủ brain yêu cầu "no slack"). Gửi qua bot Slack — dùng curl/fetch, KHÔNG dùng MCP slack tools (theo CLAUDE.md):

```bash
BOT_TOKEN=$(jq -r '.slack_bot.bot_token' private/ag_keys.json)
# DM chủ brain ↔ bot Slack, hard-coded (verified 2026-06-15: bot_token chat:write posts OK; id đổi nếu reinstall bot)
DM_CHANNEL="D0B891RD22U"
curl -s -X POST "https://slack.com/api/chat.postMessage" \
  -H "Authorization: Bearer $BOT_TOKEN" \
  -H "Content-type: application/json; charset=utf-8" \
  -d "$(jq -n --arg ch "$DM_CHANNEL" --arg text "$SUMMARY" '{channel:$ch, text:$text}')"
```

Nếu cần lookup lại chủ brain by email (phòng khi DM channel đổi): `https://slack.com/api/users.lookupByEmail?email=<email-chủ-brain>` → lấy `user.id` → `conversations.open` `{"users":"<ID>"}` → lấy `channel.id`.

**Degrade gracefully:** nếu `private/ag_keys.json` không tồn tại hoặc thiếu `slack_bot.bot_token` → SKIP gửi, in cảnh báo "Slack creds missing, report saved locally only". KHÔNG fail cả skill.

Slack message format (mrkdwn — `*bold*`, số `1.` không `•`, không `##`, không emoji):
```
*HARNESS RETRO — {YYYY-WW}*

{X} sessions · {Y} có friction · {Z} lỗi tool

*TOP FRICTION*
1. {friction 1} — ~{phút} mất
2. {friction 2}
3. {friction 3}

*ĐỀ XUẤT*
1. {proposal 1 — 1 dòng}
2. {proposal 2}

Report: 50-learning/harness-retro/{YYYY-WW}.md
```

## Dependencies

- Bun (`bun` — resolve qua `tools/bun-run.sh`)
- `~/.claude/projects/*/*.jsonl` — Claude Code transcripts (auto, không cần setup)
- `private/ag_keys.json` key `slack_bot.bot_token` (chỉ cho Slack ping — optional)
- Output dir `50-learning/harness-retro/` (tự tạo)

## CLI flags (parse-transcripts.ts)

- `--days N` — lookback (default 7)
- `--out PATH` — digest output path (default `.claude/skills/harness-retro/.digest.json`)
- `--only SUBSTRING` — chỉ scan project dir có tên chứa SUBSTRING (default: ALL)
- `--summary` — in summary người-đọc-được ra stdout (debug); không có flag này thì in JSON headline

## launchd (weekly — scheduler mặc định của chủ brain)

Plist: `.claude/skills/harness-retro/com.mybrain.harness-retro.plist` — chạy Chủ nhật 18:00.

> Plist này gọi `claude` CLI headless để chạy cả pipeline (parse → analyze → write → slack). **KHÔNG tự load** — chủ brain tự cài khi sẵn sàng:

```bash
# 1. Copy plist vào LaunchAgents
sed "s|__HOME__|$HOME|g" $HOME/my-brain/.claude/skills/harness-retro/com.mybrain.harness-retro.plist > ~/Library/LaunchAgents/com.mybrain.harness-retro.plist

# 2. Load
launchctl load ~/Library/LaunchAgents/com.mybrain.harness-retro.plist

# 3. (tùy chọn) chạy thử ngay
launchctl start com.mybrain.harness-retro

# Gỡ:
launchctl unload ~/Library/LaunchAgents/com.mybrain.harness-retro.plist
```

Log: `~/Library/Logs/harness-retro.log` (+ `.err`).

Khi chạy cả khi máy off → đăng ký qua `/schedule` (remote trigger) thay vì launchd local:
```
/schedule add harness-retro "0 18 * * 0" /harness-retro
```

## Rules

- Tiếng Việt có dấu đầy đủ trong report + Slack.
- KHÔNG emoji trong report/Slack.
- Mỗi friction point + proposal phải tie về data thật trong digest (quote / count), không bịa.
- Đề xuất phải **actionable ngay** — skill spec đủ để build, CLAUDE.md edit là exact text, allowlist là dòng JSON copy-paste được.
- Main agent KHÔNG đọc raw JSONL — chỉ đọc `.digest.json`. Giữ context sạch.
- Tối đa 3 proposals/tuần — ưu tiên cái compound nhanh nhất, đừng liệt kê 10 thứ.
- Model: cần Opus (reasoning để nối friction → đúng fix).

## Roadmap (v1 → sau)

v1 = single-developer (chủ brain), single machine. CONFIG nằm 1 chỗ đầu `parse-transcripts.ts`.
Về sau: parameterize per-developer (trỏ `projectsRoot` vào `~/.claude/projects` của từng dev) → roll-up company-wide (tie vào 9ops). **KHÔNG build multi-user infra bây giờ.**
