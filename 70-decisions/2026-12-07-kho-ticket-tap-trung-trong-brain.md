---
type: decision
date: 2026-12-07
owner: "[[Nguyễn Đình Trường]]"
reversibility: two-way
review_date: 2027-03-07
---

# Decision: Gom mọi ticket về một kho trong brain, đồ tạm để trong worktree

## Context

File của một ticket đang rải ở năm nơi: `specs/` của Momoi, `cases/` của Midorima, `reports/` của
Aomine, `tickets/` của brain và worktree. Tên file mỗi nhà một kiểu (`<TICKET>.spec-phan1-2.md`,
`-nghiem-thu-v4`… `v8`), chỉ `bot-flow.md` biết các đường dẫn, và chỉ khi phiên điều phối kịp ghi.
Cùng ngày anh chốt docs BA theo khuôn của plugin dev tham khảo và đối chiếu cách chủ brain để mọi thứ của một feature trong
`_docs/<feature>/`. `tickets/` hiện có 55 thư mục, đặt tên lẫn mã, slug và lai.

## Cấu trúc

```
Brain: tickets/<app>/                         lên git
├── INDEX.md                                  Feature · Jira · Flow · Status · Từ ngày · Ghi chú
└── <slug>/                                   slug tiếng Anh kebab-case, không mã ticket
    ├── README.md                             frontmatter trạng thái, bước hiện tại, tiến độ n/m,
    │                                         câu chờ anh, worktree, MR — điều phối ghi
    ├── BRIEF.md · SRS.md · PRD.md · SPEC.md  theo cỡ low/medium/high/xhigh (writing-ba-docs)
    ├── DESIGN.md                             brief, hướng chọn, critique, handoff, link prototype
    ├── VERIFY.md                             nghiệm thu + bàn giao, ba tầng 🔴🟡🟢, vòng mới ở trên
    ├── FEEDBACK.md                           FB-n sau bàn giao, đánh số nối tiếp
    └── parts/<tên-phần>.md                   chỉ xhigh, < 20KB

Worktree: <worktree>/.run/                    .git/info/exclude, mất theo worktree
├── log.md          điều phối
├── dev.md          tiến độ · việc kỹ thuật · gốc rễ · ## Round n
├── test-cases.md   case (Midorima đọc khi chấm)
├── test.md         ## Verify bug · ## Check n · commit · PASS|FAIL|BLOCKED
├── review.md       ## Round n
└── inventory.md    ghi đè mỗi vòng
```

- Không A/B/C: phần và mã việc đặt theo nội dung (`home-checklist`, `home-checklist-01`).
- Gọn lại cùng ngày (anh chốt): mỗi vai một file trong `.run/`, mục mới nhất ở đầu, đọc theo tiêu đề chứ
  không đọc cả file; phần xhigh thêm tên phần (`dev-<tên-phần>.md`). Thân thư và ảnh chụp để `$TMPDIR`, xoá
  sau khi dùng; không còn `messages/`, `evidence/`.
- File chỉ sinh khi có nội dung. Tối thiểu: low = `BRIEF.md` bản ngắn 5 mục + dòng `INDEX.md` (trạng thái,
  kết quả, MR ở INDEX; không README, không VERIFY) + `.run/dev.md`; medium thêm `README.md`, `SRS.md`,
  `VERIFY.md`, `test-cases.md`, `test.md`; high/xhigh thêm `PRD.md`, `SPEC.md` (xhigh `parts/`),
  `review.md`, `inventory.md`; fix = `BRIEF.md`, thêm README + VERIFY khi Level từ medium (xem dòng sửa cùng ngày bên dưới).
- Sửa cùng ngày (anh gật): trong `orcabots-orchestrator`, README/VERIFY chọn theo `Level` chốt ở cổng, áp cả feat
  lẫn fix: `low` chỉ INDEX (fix nhẹ không có VERIFY), `medium`/`high` có README + VERIFY. README tạo khi qua
  cổng spec hoặc F3, không tạo lúc mở ticket (lúc đó chưa biết cỡ). Level đổi tên thành `low`/`medium`/`high`
  (trùng thang cỡ docs; xhigh cắt phần, mỗi phần `high`), bỏ light/full và nhẹ/vừa/đủ.
- Việc anh nhờ thẳng Aomine, Midorima, Akashi (anh chốt cùng ngày): không vào kho, không ghi brain; thiếu `Run dir`
  thì bot ghi `<worktree>/.run/`, kết quả trả trong chat. Chỉ Momoi và điều phối mở ticket vào kho.
- Nhánh đặt `feat/<slug>` hoặc `fix/<slug>`, bỏ mã ticket (anh chốt cùng ngày), cùng slug với thư mục ticket; trùng
  nhánh còn tồn tại thì thêm hậu tố theo nội dung. Mã ticket chỉ còn ở `jira:` trong README và cột Jira của INDEX.
- Trạng thái (`README.md`): `todo` · `in-progress` · `on-hold` (kèm `reason`, `since`, `resume_when`) ·
  `done` (kèm `mr`) · `cancelled` (kèm `reason`, `since`). Chỉ điều phối đổi (việc anh giao thẳng Momoi thì Momoi đổi); không tự ghi lên Workspace.
  `on-hold`, `cancelled` bắt bot dừng; worktree của `cancelled` chỉ xoá khi anh gật.
- Áp cho mọi flow (`brain-flow`, `brain-fix`, `orcabots-orchestrator`, `brain-design`).
- Khởi đầu mới (anh chốt cùng ngày): xoá hẳn mọi ticket cũ — brain `tickets/` (57 mục, 138MB, 75 file
  đã commit còn trong lịch sử git) và `specs/`, `cases/`, `reports/`, `reviews/` của bot. Worktree cũ không đụng.

## WHY

- Một ticket một thư mục: anh và điều phối mở một chỗ là thấy hết, không phải nhớ năm đường dẫn.
- Brain đã có sẵn quy ước `tickets/<repo>/<việc>/` (`CLAUDE.md`) và luật `.gitignore` chỉ giữ đề bài
  với kết luận; điều phối và Aomine vốn đã ghi vào đó, không phải dựng hạ tầng mới.
- Đồ tạm nằm trong worktree nên vòng đời khớp ticket: worktree xoá sau merge thì đồ tạm đi theo, không
  cần ai nhớ dọn, và brain không phình vì log.
- Slug thay mã: một feature kéo qua nhiều ticket (vd một feature import/export kéo qua hai ticket), đúng
  cách `DOCS-STANDARD.md` và chủ brain đặt tên.
- Năm trạng thái theo kiểu Jira (ít, có hold và cancel) đủ để biết ticket nào dừng, bỏ, vì sao.

## Alternatives considered

- **Repo git riêng cho đội bot (`~/Workspaces/bots/work`)** — Rejected because: phải dựng repo và
  script đồng bộ mới, trong khi brain đã có quy ước và luật git sẵn.
- **Nhà Momoi làm kho** — Rejected because: ticket fix không qua Momoi nên lệch vai; bốn bot ghi vào repo
  của một bot làm lẫn lịch sử; Momoi grep trong nhà mình sẽ quét cả kho.
- **`docs/features/<slug>/` trong repo app** — Rejected because: log, báo cáo làm bẩn lịch sử repo app,
  mỗi lần ghi phải commit, lệch `DOCS-STANDARD.md` của team.
- **Để đồ tạm trong brain (`.run/` cạnh docs)** — Rejected because: anh không muốn tiến trình làm việc
  nằm trong brain.

## Tradeoff accepted

- Case, kết quả test, review, báo cáo vòng mất đồng bộ git (trước nằm trong repo bot): chỉ còn trên máy,
  xoá worktree là mất. Thứ đáng giữ phải chép vào `VERIFY.md` trước khi đóng.
- Đợt sửa lớn: `.gitignore`, `CLAUDE.md`, `brain-flow`, `brain-fix`, `orcabots-orchestrator`, `brain-design`,
  `brain-rules`, `writing-ba-docs`, SOUL các bot, `code-rules`, `tc-table`. Sửa sót là bot ghi nhầm chỗ.
- Bot ghi vào brain; file lên remote mỗi giờ nên docs tuyệt đối không chép token, `.env`.
- Phải có worktree ngay khi nhận ticket, kể cả lúc mới xác minh bug.
- Mất hẳn lịch sử ticket cũ chỉ nằm trên máy (~143MB), kể cả trạng thái vài ticket đang dở
  đang dở; muốn làm tiếp phải dựng lại từ MR, Workspace và worktree.

## Reversibility

- two-way door
- Revert bố cục: đổi lại đường dẫn trong các skill và SOUL. Việc xoá ticket cũ thì không revert được.

## Review

- **Review date**: 2027-03-07
- **Success criteria**: mọi ticket mới từ 07/12 có dòng trong `INDEX.md` đúng trạng thái (Level từ medium có thêm
  thư mục slug với `README.md`); không còn file ticket mới nào trong `specs/`, `cases/`, `reports/` của bot; anh trả
  lời được "ticket X đang ở đâu" bằng cách mở một file.
