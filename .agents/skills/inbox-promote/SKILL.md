---
name: inbox-promote
description: Quét 00-inbox/ files > 7 ngày, suggest folder đích, move sau confirm (git mv giữ history)
---

# /inbox-promote

## Khi nào dùng

- Cuối tuần, trước khi chạy `/weekly`.
- Khi inbox > 10 files (overflow).
- Khi muốn dọn dẹp brain folder.

## Quy trình

1. List `00-inbox/*.md` có mtime > 7 ngày: `find 00-inbox -name "*.md" -mtime +7 -not -name "README.md"`.
2. Đếm tổng → in "Inbox có N files cần promote (older than 7 days)".
3. Cho mỗi file:
   - Đọc đầu 30 dòng (Read với limit)
   - Phân loại theo logic `/new-note` decision tree (dựa trên content type)
   - Suggest folder đích
4. In bảng dạng:
   ```
   <file>.md  →  <target-folder>/  (lý do: <1 dòng>)
   ```
5. Hỏi user:
   - "Accept all suggestions?" (default Y)
   - Hoặc per-file override: nhập số index → folder mới
6. Cho mỗi file confirmed:
   - `git mv 00-inbox/<file>.md <target-folder>/<file>.md` (giữ git history)
   - Nếu trùng tên target: prefix date `git mv 00-inbox/foo.md 50-learning/$(date +%Y-%m-%d)-foo.md`
7. In count before/after.
8. Output: số file đã promote + list path mới.

## Routing logic (same as /new-note)

- Decision-like → `70-decisions/` (BUT: prompt user run `/decision` để add WHY/tradeoff đúng)
- Meeting note → `20-meetings/`
- Person profile → `90-reference/people/`
- Project context → `30-projects/`
- Retro / bài đọc → `50-learning/`
- Bẫy kỹ thuật / điều Claude phải nhớ → KHÔNG move — flag để anh gọi `/brain-memory`
- How-to → `60-guides/`
- Reference → `90-reference/`
- Không rõ + không đủ data → SKIP (leave in inbox, flag "stale, consider deleting")

## Notes

- KHÔNG tự delete file — chỉ move hoặc skip. chủ brain tự delete sau review.
- Goal: inbox < 10 active files. Nếu sau promote vẫn > 10: warn "inbox vẫn quá đầy, consider delete stale notes".
- Skip protected files: `README.md`, `.gitkeep`, hidden files.
- Trước khi `git mv`: verify đang ở git repo (check `.git/`). Nếu không: dùng `mv` thay.
- Sau promote: suggest user commit `git commit -m "chore: promote N inbox files"`.
