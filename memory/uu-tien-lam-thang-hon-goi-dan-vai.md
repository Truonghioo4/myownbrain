---
name: uu-tien-lam-thang-hon-goi-dan-vai
description: Bug đã rõ gốc rễ và nhỏ thì làm thẳng, đừng dựng flow nhiều vai — chủ brain đã cắt giữa chừng một lần
metadata:
  type: feedback
---

Ngày 2026-09-29, giữa lúc `brain:fix` đang chạy đúng quy trình cho một ticket, chủ brain cắt ngang:
*"bỏ các agent đi, em fix luôn giúp anh"*. Trước đó cũng đã thu hẹp một lượt: *"phần verify chưa
cần test app thật nhé, verify trong code là được"*.

**Vì sao:** Lượt đó chạy hết A (xác minh) → B (gốc rễ) → 1 (brief) → 2 (cổng duyệt brief) mới tới
lúc viết dòng code đầu tiên — bốn lượt gọi vai cho một fix ~50 dòng. Artifact không vô ích (cổng
bước 2 bắt được 2 Blocker thật, trong đó một cái gây 500 trên đường ghi nóng nhất), nhưng nhịp
lệch hẳn so với cỡ việc, và phần lớn thời gian là chờ.

**Áp dụng thế nào:** Bug đã có gốc rễ rõ và phạm vi ≤ vài file → làm thẳng. Vẫn giữ nguyên hai thứ
không được bỏ: **test tái hiện bug phải đỏ trước khi sửa**, và **tự soi `rules` trước khi báo xong**
(lượt đó tự soi ra 3 vi phạm luật code của repo do chính mình viết). Chỉ dựng flow đầy đủ khi thật sự chạm
schema / auth / nhiều shop, hoặc khi chủ brain gọi tên nó.

Cùng họ với [[hoi-quyet-dinh-bang-askuserquestion]]: cả hai đều là chỉnh nhịp làm việc — hỏi thì
hỏi thành cổng bấm được, làm thì đừng chen thêm tầng trung gian không ai cần.
