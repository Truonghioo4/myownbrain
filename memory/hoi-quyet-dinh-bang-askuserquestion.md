---
name: hoi-quyet-dinh-bang-askuserquestion
description: "Mọi điểm cần chủ brain quyết phải hỏi bằng AskUserQuestion, không hỏi bằng văn xuôi"
metadata:
  type: feedback
---

Chỗ nào cần chủ brain quyết thì hỏi bằng **`AskUserQuestion`**, không gài câu hỏi vào
văn xuôi cuối response.

**Vì sao:** Chủ brain nêu ngày 2026-09-25, sau khi hai câu hỏi liên tiếp của một phiên
`brain:fix` (cắt verify UI · đọc Jira hay không) bị chìm trong văn xuôi và **không được
trả lời**, khiến công việc treo trong khi vẫn có agent chạy. Câu hỏi dạng văn xuôi đòi
người đọc tự nhận ra rằng mình đang bị hỏi, còn `AskUserQuestion` thì dựng lựa chọn
thành một cổng thật — thấy ngay và bấm được.

**Áp dụng thế nào:** Gom mọi điểm chưa quyết rồi hỏi **một lượt** (tool nhận tối đa 4
câu, `multiSelect` khi các lựa chọn không loại trừ nhau). Mỗi option ghi rõ **đánh đổi**,
đặt khuyến nghị lên đầu kèm chữ "(khuyến nghị)". Vẫn giữ nguyên luật hỏi-một-lần của
`flow` bước 1: đừng hỏi lẻ nhiều lượt, vì chờ người là khoản đắt nhất của cả quy trình.
Việc nào không phụ thuộc câu trả lời thì **làm trước**, đừng đứng chờ.

Liên kết: [[tom-tat-bang-sau-moi-response]] — cùng nhóm luật về cách trình kết quả cho
chủ brain.
