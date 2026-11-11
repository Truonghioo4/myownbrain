---
name: read-guard
description: PreToolUse hook chặn Edit/Write/NotebookEdit một file ĐANG TỒN TẠI mà chưa được Read trong session hiện tại — diệt friction #1 của harness-retro ("File has not been read yet"). Fail-open tuyệt đối, im lặng với file mới. Use when user says "read-guard", muốn xem/sửa/tắt guard, hoặc hỏi về read-before-edit hook.
---

# read-guard — read-before-edit deterministic guard

Vá **friction #1** của harness-retro (top 3 tuần liền): agent sửa file "quen tay"
(`MEMORY.md`, `SKILL.md`, `settings.json`, file vừa tạo bằng Bash/heredoc) mà quên Read
→ runtime trả `"File has not been read yet"` → mất 1-2 round-trip. Rule prose trong
`.claude/CLAUDE.md` đã chạm trần hiệu lực nên nâng thành guard cứng (bài học của
[constitutional-gate](../constitutional-gate/SKILL.md)).

## Cơ chế

```
Read <file>  ──PostToolUse(Read)──▶  gate.ts --track   → ghi path vào .seen/<session>.txt
Edit/Write   ──PreToolUse──────────▶  gate.ts           → path tồn tại + chưa Read? deny : pass
```

- **PreToolUse** `Edit|Write|NotebookEdit`: nếu target là file ĐANG TỒN TẠI mà chưa Read
  trong session này → `deny` kèm hint. File MỚI (chưa tồn tại trên disk) → pass im lặng
  (Write file mới không cần Read).
- **PostToolUse** `Read`: append path đã Read vào seen-store của session.
- State: `.seen/<session_id>.txt` (gitignored, 1 path/dòng, append-safe).

## Nguyên tắc an toàn

**FAIL-OPEN TUYỆT ĐỐI.** Mọi điểm không chắc chắn (parse lỗi, thiếu `session_id`,
seen-store không đọc được, path lạ) → passthrough, để runtime lo. Hook chỉ được phép
GIẢM friction, không bao giờ chặn nhầm một edit hợp lệ.

> Lưu ý: runtime Claude Code vốn ĐÃ chặn Edit/Write file chưa Read (chính là lỗi
> "File has not been read yet"). read-guard không xoá được round-trip đó (hook không
> đánh dấu file là đã-đọc được) — giá trị của nó là **message rõ ràng, session-aware,
> im lặng với file mới**, cộng với deterministic guard nếu runtime đổi hành vi. Phần
> đổi hành vi model thật sự nằm ở rule trong `.claude/CLAUDE.md` mục "Tool hygiene".

## Tắt / bật

MyOwnBrain: **đã gỡ khỏi `.claude/settings.json` ngày 11/11/2026** — lý do và số đo ở `CLAUDE.md`, mục
"Chỗ cố ý khác chuẩn". Muốn bật lại thì khai lại hai mục wiring dưới đây.

- Tắt tạm: thêm `"READ_GUARD": "off"` vào block `env` của `.claude/settings.json`,
  hoặc `export READ_GUARD=off` ở shell TRƯỚC khi mở `claude` (inline `READ_GUARD=off <cmd>`
  KHÔNG ăn — hook đọc env của process Claude Code, không phải của lệnh bash con).
- Wiring: `.claude/settings.json` → `hooks.PreToolUse` (matcher `Edit|Write|NotebookEdit`)
  + `hooks.PostToolUse` (matcher `Read`, arg `--track`).

## Test

```bash
# unread existing → deny json; new file → empty; sau --track cùng file → empty
echo '{"session_id":"t","cwd":"'"$PWD"'","tool_name":"Edit","tool_input":{"file_path":"'"$PWD"'/CLAUDE.md"}}' \
  | sh .claude/hooks/bun-run.sh .claude/skills/read-guard/gate.ts
```
