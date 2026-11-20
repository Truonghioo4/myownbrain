---
name: sua-tai-cho-khong-ve-lai-frame
description: "Frame đã có trên canvas OpenPencil thì chỉ sửa đúng chỗ cần sửa, không xoá hay vẽ lại cả frame"
metadata:
  node_type: memory
  type: feedback
  originSessionId: b5802634-161e-4163-a817-417a9459029f
  modified: 2026-11-20T07:41:08.781Z
---

Khi một frame đã có trên canvas OpenPencil (hay bất kỳ bản thiết kế đã vẽ), chỉ sửa đúng node cần sửa tại chỗ. Không xoá rồi vẽ lại cả frame, và dặn agent giao việc y như vậy.

**Vì sao:** Anh nhắc nhiều lần ngày 20/11/2026 ("đừng có vẽ lại cả frame", "sửa đúng chỗ cần sửa trên frame có sẵn"). Vẽ lại làm mất những chỉnh tay đã duyệt, đổi id node và tốn thời gian.

**Áp dụng thế nào:** Dùng batch_get để tìm node, rồi update_node, set_node_text hoặc batch_design nhắm đúng node đó. Chỉ vẽ lại cả frame khi anh nói rõ, hoặc khi frame chưa tồn tại. Brief cho agent hi-fi phải ghi "sửa tại chỗ, không vẽ lại frame".

Liên kết: [[uu-tien-lam-thang-hon-goi-dan-vai]]
