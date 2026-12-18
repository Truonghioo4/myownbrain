# SKILLS.md — danh mục skill

Hai nguồn, gọi khác nhau. Mô tả đầy đủ và điều kiện kích hoạt nằm ở `description` trong
`SKILL.md` của từng skill — đó là nguồn thật; thêm hay bỏ skill thì sửa cả bảng này.

## Skill của brain — `/brain-<tên>` (Codex: `$brain-<tên>`)

Thư mục `.agents/skills/brain-*` (cấp dự án của brain, cạnh skill chuẩn; `.claude/skills` là symlink tới đây), có trong phiên `claude-brain`/`codex-brain`
mở từ **mọi repo** (`tools/brain-shell.zsh`).

| Nhóm | Skill | Dùng khi |
|---|---|---|
| Giữ brain | `memory` | Ghi điều về chủ brain hoặc việc dở (có cổng duyệt) |
| | `rules` | Trước việc khó đảo ngược hoặc trước khi báo xong |
| | `secrets` | Lấy token từ `private/keys.json` |
| | `commit` | Commit hai dòng, không chữ ký AI, hỏi trước khi push |
| Làm code | `flow` | Giao task nhiều vai |
| | `fix` | Sửa bug nhiều vai, điều tra gốc rễ trước |
| | `playwright` | Lái trình duyệt, E2E |
| | `manual-test-rbt` | Test case, regression thủ công |
| Công cụ | `gws` | Gmail, Drive, Calendar, Docs, Sheets (gửi mail phải được duyệt) |
| Khác | `video` | Video giải thích kỹ thuật |

Vai agent (`brain-dev`, `brain-qa-tester`, `brain-reviewer`, …) ở `.agents/agents/` (`.claude/agents` là symlink tới đây).

## Skill của chuẩn brain gốc — `/<tên>`

Cũng ở `.agents/skills/`. Skill dự án, **chỉ có khi mở phiên trong thư mục brain**.

| Nhóm | Skill | Dùng khi |
|---|---|---|
| Nhịp thời gian | `today` · `weekly` · `month` · `quarter` | Đầu ngày · cuối tuần · cuối tháng · cuối quý |
| | `emerge` | Thấy mình đang trôi — rút 1 việc làm ngay |
| Ghi nhanh | `meeting` · `decision` · `new-note` · `inbox-promote` | Họp · quyết định có WHY + tradeoff · note chưa biết để đâu · dọn `00-inbox/` |
| Tri thức | `extract-wisdom` · `summarize-meeting` · `notes-to-doc` | Bài dài · transcript họp · gom note thành tài liệu |
| Chia sẻ | `share-gist` | Đẩy snippet ra gist |
| Vận hành | `git-pull` · `sync-brain` | Vào repo · đồng bộ brain |
| Product | `product-step1-brief-to-spec` → `product-step2-taskgraph` → `product-step3-code` · `product-e2e` | Brief → PRD/SRS/SPEC → task graph → code |
| Soát | `audit-sessions` · `audit-skills` · `harness-retro` | Lộ key/thói quen · skill hỏng · tự cải tiến hằng tuần |
| Thêm riêng | `orcabots-orchestrator` · `design-build` · `vercel-cli-with-tokens` · `gen-anki-card` | Giao ticket cho đội bot Orca · dựng/sửa màn trên OpenDesign · deploy Vercel bằng token · thẻ Anki Anh–Việt |
| Hook (không gọi tay) | `read-guard` (đã gỡ khỏi settings, xem CLAUDE.md) | Bắt Read trước Edit |

Skill `commit` của chuẩn **cố ý không chép** — dùng `/brain-commit` (lý do ở `CLAUDE.md`).
