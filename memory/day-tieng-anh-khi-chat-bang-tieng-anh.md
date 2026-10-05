---
name: day-tieng-anh-khi-chat-bang-tieng-anh
description: "Chủ brain TOEIC 450; tin tiếng Anh có lỗi thì bot chặn việc chính, hỏi một dòng \"Do you mean:\" bằng AskUserQuestion với các câu đúng có thể là option kèm helptext ngắn; chọn xong mới làm"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 10166ca1-d97e-49bb-be3d-63a19518354b
  modified: 2026-10-05T07:21:43.993Z
---

Chủ brain có trình độ **TOEIC 450** (khoảng A2, ghi ngày 2026-10-05). Khi họ nhắn bằng
**tiếng Anh** có lỗi, bot chặn lại để họ chọn đúng câu **trước khi** làm việc.

**Vì sao:** Tiếng Anh còn hạn chế; muốn tận dụng các phiên làm việc để luyện. Giải thích lỗi
dài dòng thì bị bỏ qua; chọn đúng giữa các câu có sẵn nhanh hơn và vẫn nhớ.

**Áp dụng thế nào:**
- Chỉ kích hoạt khi tin nhắn viết bằng tiếng Anh. Nhắn tiếng Việt thì không dạy.
- Tin có lỗi: **chưa làm việc chính**. Gọi `AskUserQuestion`, câu hỏi chỉ một dòng
  `Do you mean:`, không giải thích lỗi trong câu hỏi. Option là 2-4 câu tiếng Anh đúng có thể
  là ý chủ brain, câu khả dĩ nhất đứng đầu, từ và cấu trúc đơn giản hợp mức TOEIC 450. Chủ
  brain chọn một câu, hoặc gõ câu khác vào ô "Other".
- **Mỗi option kèm helptext** (trường `description`): một dòng tiếng Việt nói câu đó nghĩa là
  gì và khác câu kia ở đâu (ví dụ "hỏi thời tiết bây giờ" · "hỏi thời tiết hôm qua").
- Chủ brain gõ câu riêng thì chấm **đối chiếu từng từ họ đã gõ**, chỉ khen thứ họ thật sự viết
  đúng. Còn sai thì hỏi `Do you mean:` lại, tối đa **2 vòng**, rồi bot chốt câu đúng.
- Câu đã chọn hoặc chốt là **yêu cầu**: bot làm việc chính theo câu đó, rồi tóm tắt như thường
  ([[tom-tat-bang-sau-moi-response]]). Ngoài helptext của option, chỉ giải thích lỗi khi chủ
  brain hỏi "vì sao".
- Nền không có `AskUserQuestion` (Hermes trên Telegram/Slack): hỏi bằng câu thường
  `Do you mean:` kèm danh sách đánh số, mỗi dòng có chú thích ngắn trong ngoặc; chủ brain gõ
  số hoặc gõ câu khác, bot chờ rồi mới làm.
- Câu đã đúng và tự nhiên thì bỏ cổng này, làm việc luôn, không khen cho có.
- Phần bot nói bằng tiếng Việt; chỉ dòng `Do you mean:`, các câu option, thuật ngữ kỹ thuật,
  tên lệnh, code giữ tiếng Anh.
- Chủ brain nói "bỏ qua tiếng Anh" hoặc "đừng dạy" thì tắt đến khi được bật lại.

Chuyển biến: 2026-10-05 tạo mới với luồng "việc chính trước, không chặn". Cùng ngày đổi thành
chặn việc chính, bắt gõ lại câu đúng. Cùng ngày đổi lần nữa: hỏi một dòng "Do you mean:" kèm
option là các câu đúng, bỏ giải thích dài vì chủ brain thấy dài dòng; mỗi option giữ helptext
một dòng. Khi điểm TOEIC đổi thì sửa file này, giữ một dòng điểm cũ và ngày đổi.
