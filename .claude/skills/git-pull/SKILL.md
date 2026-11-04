---
name: git-pull
description: Start of context-switch vào repo — fetch + sync state + show last commits + suggest next
---

# /git-pull

## Khi nào dùng

- Bắt đầu work trong 1 repo (sáng đầu ngày, sau khi switch task).
- Sau khi pull brain folder từ máy khác sang.
- Trước khi tạo branch mới / start feature.

## Quy trình

1. Hỏi repo path nếu chưa rõ (default `pwd` hiện tại).
2. `cd <repo>`. Verify `.git/` tồn tại; nếu không: error "not a git repo".
3. Run sequence:
   ```bash
   git fetch --all --prune --quiet
   git status --short
   ```
4. Show state:
   - Branch hiện tại + upstream
   - Ahead/behind count: `git rev-list --left-right --count HEAD...@{u}`
   - Local commits chưa push: `git log --oneline @{u}..HEAD` (nếu có)
   - Remote commits chưa pull: `git log --oneline HEAD..@{u}` (nếu có)
5. Sync logic:
   - **Clean tree + behind**: `git pull --rebase --autostash`
   - **Dirty + behind**: stash → pull → pop (warn nếu conflict khi pop)
   - **Ahead only**: skip pull, note "có N commit local chưa push"
   - **Diverged**: warn, suggest manual review (rebase vs merge)
6. Show last 3 commits sau pull: `git log --oneline -3`.
7. Nếu repo path = `~/Workspaces/MyOwnBrain` HOẶC folder có `CLAUDE.md` + `ABOUT-ME.md`: trigger `/sync-brain` flow thêm.
8. Suggest next action dựa context:
   - Branch main + clean → "Tạo branch mới: `git checkout -b feature/...`"
   - Đang trong branch feature → "Continue: <last commit message>"
   - Có PR đang open → "Review PR #N: gh pr view <N>"

## Output

```
=== /git-pull — <repo-name> ===

Branch: <branch>  ahead <N>, behind <M>
Pull: <pulled N commits | nothing to pull | conflict — manual>

Last 3 commits:
  abc1234  message
  def5678  message
  ghi9abc  message

Suggested next:
  → <concrete action>
```

## Notes

- KHÔNG force pull. KHÔNG `git reset --hard`. Conflict resolve thủ công.
- `--autostash` an toàn — pop stash thất bại thì keep stash, không lose work.
- Brain folder special: cũng chạy `tools/sync.sh` để sync 2-chiều với 60-guides/sync-setup.md flow.
- Nếu fetch fail (network / auth): show error, suggest `gh auth status` hoặc check SSH key.
- KHÔNG auto-create branch — chỉ suggest.
