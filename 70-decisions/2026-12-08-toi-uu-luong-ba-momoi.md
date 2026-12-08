# Tối ưu luồng BA (Momoi)

08/12/2026. Anh chốt từng câu sau review 4 góc (luật, transcript 10 phiên, chất lượng spec, bàn giao).

## Vì sao

Mỗi lượt Momoi 22–47 phút mới trả lời; spec 19–49 KB, phần dev/QA dùng được ~33–58%. Gốc đo được: compact
10 lần ở ngưỡng 200K, 267 lệnh grep so với 6 lần codegraph, subagent soát 4–8 phút/lượt, viết lại cả file,
viết docs trước khi chốt cỡ. Luồng bàn giao có chỗ gãy: mọi câu trả lời của anh thành "duyệt", thư giao Momoi
không có Level, cỡ high dừng sau BRIEF mà điều phối không có nhánh.

## Đã chốt

| # | Quyết định |
|---|---|
| 1 | Cổng: `spec approved` (Momoi đặt approved) · `spec changes: …` (sửa, giữ draft, trình lại) |
| 2 | Thư §1 có `Level:` + `Type: feat`; lệch tiêu chí → `size mismatch` rồi chờ `size confirmed` |
| 3 | Bỏ điểm dừng sau BRIEF ở high; một cổng; AC chờ Q là một dòng giữ chỗ |
| 4 | Luồng bot không có vòng hỏi trước khi viết; giao thẳng hỏi qua Needs you |
| 5 | Momoi `autoCompactWindow` 400K; effort medium |
| 6 | Giữ bảng `path:line` ở BRIEF §2, ép codegraph trước grep |
| 7 | AC chỉ gồm thứ luồng tự kiểm; kiểm ngoài luồng → `Kiểm sau bàn giao` (không mã `AC-`) |
| 8 | Không thêm luật "lệnh khả thi" (anh chọn để nguyên) |
| 9 | Đề xuất chưa chốt: AC một dòng `chờ Q-xx` |
| 10 | Câu kích hoạt: `spec review gaps`, `docs change` (Momoi sửa ngay), `Pending docs changes` / `docs updated` (Aomine) |
| 11 | Băm mọi file docs có trong Ticket dir theo thứ tự BRIEF PRD SRS SPEC; PRD vào soát spec ở high |
| 12 | Aomine luôn hỏi thẳng Momoi về spec; quyết định của anh vẫn qua người giao |
| 13 | Giao thẳng Momoi: Momoi gửi Midorima `review spec` (medium+), không SHA, thư 4b cho Aomine, `Worktree:`, chỉ Needs you, xhigh qua điều phối |
| 14–20 | Một khuôn báo cáo, một bảng cỡ, target mặc định `bot`, builder check một chỗ, Update đọc hẹp, một luật Lịch sử đổi, `R-xx` một chỗ, SRS §3.9 Hướng dẫn test, bỏ `CODEBASE_CONTEXT`, `Type: feat`, `Kiểm ở: unit | real app`, hạn chờ high 120 phút |

Báo cáo chi tiết (scratchpad, tạm): `review-momoi-{rules,sessions,output,handoffs}.md`.

## Đánh đổi

- Không trần cỡ docs (anh chọn): spec vẫn có thể dài; chỉ cắt phần thừa theo nội dung.
- Effort medium, bỏ subagent soát: chất lượng spec phải đo lại ở ticket medium tới.
- Aomine hỏi thẳng Momoi: điều phối không còn thấy hết câu hỏi về spec.

Review: 08/03/2027 — đo lại thời gian trả lời đầu, số lần compact, tỉ lệ AC kiểm được.
