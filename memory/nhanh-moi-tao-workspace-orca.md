---
name: nhanh-moi-tao-workspace-orca
description: "Việc cần nhánh mới thì tạo workspace Orca riêng (orca worktree create), không switch nhánh ở repo chính"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 50e05329-5fd5-4cfd-98fd-38fe5ccfd779
  modified: 2026-11-06T04:12:35.245Z
---

Mọi việc cần nhánh mới (kể cả khi giao dev trong flow) đều làm trong một workspace Orca riêng tạo bằng `orca worktree create`. Repo chính giữ nguyên `master`, không `git checkout -b` / switch nhánh ở đó.

**Vì sao:** 06/11/2026, dev của flow MS-TEAMS-INTEGRATION tạo nhánh `feat/teams-integration` và sửa thẳng trong repo chính `booking`. Chủ brain sửa lưng: "tạo workspace riêng cho nhánh bằng orca thay vì switch master nhé, lần sau đừng tái phạm".

**Áp dụng thế nào:**
- Tạo workspace trước khi giao dev hay tự sửa code; prompt của dev ghi rõ đường dẫn workspace và cấm đụng repo chính.
- Orca slug hoá tên nhánh (feat/x → feat-x): đổi lại bằng `git branch -m`.
- Dựng đủ workspace trước khi giao: node_modules, .env gitignored, codegraph init --yes, marker .flow-active trong workspace. Bẫy dựng node_modules: [[orca-worktree-node-modules]].
