---
name: sync-brain
description: Manual sync brain folder — chạy tools/sync.sh, hiển thị status, check log, suggest auto-sync
---

# /sync-brain

> **MyOwnBrain:** brain ở `~/Workspaces/MyOwnBrain`, auto-sync 1 tiếng bằng `tools/brain-sync.sh`
> (LaunchAgent `com.truongnd1.brain-sync`, không có `tools/sync.sh`, không `-X theirs` — conflict giữ cả
> hai bản). Ở đây skill này làm: `bash tools/brain-sync.sh` (sync ngay) → `tail -5
> ~/Library/Logs/brain-sync.log` → `git status -sb` → `git log --oneline -3`. Log có `stall`/`notify`
> thì đọc dòng đó cho anh. Chưa cài lịch thì `bash tools/brain-sync.sh install`. Bỏ qua các bước 3–8
> và mục Notes bên dưới.

## Khi nào dùng

- Trước khi switch máy (sync state lên cloud).
- Sau khi vừa pull brain từ máy khác (verify pull đầy đủ).
- Khi nghi sync stale (đã 1 ngày chưa sync, hoặc nghi conflict).

## Quy trình

1. Verify đang ở brain folder: check `CLAUDE.md` + `ABOUT-ME.md` tồn tại.
   - Nếu không: hỏi path, default `~/my-brain`. `cd` vào.
2. Check git remote: `git remote -v`.
   - Nếu không có `origin`: in "Chưa có remote — đọc 60-guides/sync-setup.md để setup GitHub/GitLab private repo". Exit.
3. Check `tools/sync.sh` exists + executable:
   - Nếu không: in "tools/sync.sh không tồn tại — đọc 60-guides/sync-setup.md section 'Phương án A' để tạo". Exit.
   - Nếu không executable: `chmod +x tools/sync.sh`.
4. Run sync:
   ```bash
   bash tools/sync.sh
   ```
   Capture stdout + stderr + exit code.
5. Show kết quả:
   - Exit code 0: in "Sync OK"
   - Exit code != 0: dump full output + last 20 lines `tools/sync.log` (nếu có)
6. Verify post-sync:
   ```bash
   git log --oneline -3
   git status
   ```
7. Show last sync time từ `tools/sync.log` mtime.
8. Nếu đây là lần đầu (sync.log không tồn tại trước khi chạy):
   - Suggest "Setup auto-sync 30 phút — đọc 60-guides/sync-setup.md section 'Phương án A'"

## Output

```
=== /sync-brain — ~/my-brain ===

Remote: origin → <url>
Pull: <N commits | nothing>
Local commits pushed: <N>
Conflict: <none | resolved with theirs | manual needed>

Last 3 commits:
  abc1234  message
  def5678  message
  ghi9abc  message

Last sync: <ISO timestamp from log mtime>
Status: OK
```

## Troubleshooting

| Symptom | Action |
|---|---|
| `Permission denied (publickey)` | `gh auth status` / setup SSH key cho GitHub/GitLab |
| `refusing to merge unrelated histories` | First-time sync: `git pull origin main --allow-unrelated-histories -X theirs` |
| `Your branch and 'origin/main' have diverged` | Mở `tools/sync.log`, conflict resolve thủ công |
| `nothing to commit, working tree clean` + remote behind | Bình thường — pull only, no push |

## Notes

- `sync.sh` default merge `-X theirs` khi conflict — remote thắng. KHÔNG dùng `-X ours`.
- Sync 2-chiều: commit local changes (nếu có) → pull → push.
- KHÔNG run sync nếu đang giữa rebase / merge conflict — fix conflict trước.
- Auto-sync (launchd / cron) chạy mỗi 30 phút — manual `/sync-brain` chỉ khi muốn ngay.
- Verify pre-sync: KHÔNG có credential trong staged files. `sync.sh` `git add -A` tất cả — nếu chủ brain vô tình tạo file `.env` ở root sẽ bị commit.
