---
name: tu-chon-khi-giao-nghien-cuu-cai-tien
description: "Việc \"nghiên cứu xem còn cải tiến gì\" thì tự chọn mục và làm luôn, không bắt chủ brain chọn từ danh sách"
metadata:
  node_type: memory
  type: feedback
  originSessionId: ece26e6b-f9d9-47d1-b8b3-9afcfc90582d
  modified: 2026-09-30T02:49:05.031Z
---

Khi chủ brain giao kiểu *"nghiên cứu xem còn update được gì"*, tự chọn mục đáng làm và **làm luôn**,
không trình danh sách rồi bắt chọn. `AskUserQuestion` chỉ dành cho quyết định **khó đảo ngược**
hoặc có **đánh đổi thật** mà chủ brain phải cân.

**Vì sao:** Ngày 2026-09-30, lượt cập nhật brain từ một plugin dev tham khảo: đợt 2 em trình 7 mục bằng
`AskUserQuestion` multiSelect, chủ brain **từ chối tool** và nói *"em tự nghiên cứu xem cần update
thêm gì nhé"*. Đợt 1 hỏi chọn 5 mục thì chủ brain tick hết cả 5 — câu hỏi không đổi được gì, chỉ
thêm một vòng chờ.

**Áp dụng thế nào:** Tự quyết mục nào làm, nói rõ đã chọn gì và vì sao, mục nào bỏ và vì sao. Vẫn
giữ nguyên các cổng thật: commit/push, sửa memory (`[CHỜ DUYỆT]`), việc chạm production hay tốn
tiền (`rules` §3). Bổ sung cho [[hoi-quyet-dinh-bang-askuserquestion]], không thay nó: cái đó dạy
*hỏi thế nào*, cái này dạy *khi nào không cần hỏi*. Cùng họ [[uu-tien-lam-thang-hon-goi-dan-vai]].
