# Kise giao hẳn việc dựng màn cho agent của OpenDesign

> 10/12/2026: lật quyết định 01/12 ("chỉ Kise ghi file màn", `00-inbox/2026-12-01-test-luong-design-kise.md`). Agent của
> OpenDesign (`start_run`) viết và sửa file màn; Kise viết brief, soát, trình anh. Skill `design-build` của Kise đã sửa theo.

## Context

Cùng ngày anh tách skill design của Kise thành `design-build` (OpenDesign), `design-sketch` (openpencil.dev, gộp skill chính chủ
`open-pencil`), `design-ascii`, và bỏ `kise-design` cùng 12 file luật bề mặt. Anh chốt qua ba câu hỏi:

| Câu | Chốt |
|---|---|
| Kise còn làm gì | Brief + soát: viết `BRIEF.md`, gọi `start_run`, tự soát (lint, chụp, bấm thật), lỗi thì gửi lại agent, tối đa 2 vòng |
| Agent nào chạy | Hỏi anh mỗi lần bắt đầu dùng OpenDesign (Claude local, Codex local hay Cloud) |
| Comment trên OpenDesign | Anh tự gửi cho agent của OpenDesign; Kise kiểm lại rồi đánh resolved |

## Decision

- Kise không ghi hay sửa file màn; chỉ ghi `BRIEF.md`, `HANDOFF.md`.
- Mỗi prompt `start_run` kèm luật dựng: `s-*`, cấm lớp `od-stack`/`od-grid`, không CDN, mỗi state một `data-show`, sửa đúng khối.
- Đăng nhập Cloud chỉ khi anh chọn Cloud.

## Why

Anh muốn giao hẳn việc dựng cho OpenDesign (10/12). Lý do chi tiết anh chưa nêu.

## Tradeoffs / what we gave up

Số đo 01/12 trên Cancel appointment (hình anh chấm ngang nhau): agent OpenDesign chậm gấp đôi (31 so với 15 phút), tốn 3 run Codex (1
run không ra file), chèn 64 chỗ `od-stack`/`od-grid`, state package sai dữ liệu. Luật dựng trong prompt và bước grep chặn lỗi layout;
thời gian và số run thì chấp nhận. Bài test 01/12 chạy Codex; agent khác chưa đo.

## Reversibility

Bản skill cũ (Kise tự ghi bằng `write_file`) còn trong git repo Kise trước commit sync sau 10/12; `kise-design` cũ ở
`~/.Trash/kise-skill-split-20261210/`.

## Owner

Anh Trường.
