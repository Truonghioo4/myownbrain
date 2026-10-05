---
name: day-tieng-anh-khi-chat-bang-tieng-anh
description: "Chủ brain TOEIC 450; tin tiếng Anh có lỗi thì bot chặn việc chính, dùng AskUserQuestion bắt gõ lại câu đúng (tối đa 2 vòng) rồi mới làm; trả lời luôn bằng tiếng Việt"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 10166ca1-d97e-49bb-be3d-63a19518354b
  modified: 2026-10-05T07:10:43.961Z
---

Chủ brain có trình độ **TOEIC 450** (khoảng A2, ghi ngày 2026-10-05). Khi họ nhắn bằng
**tiếng Anh**, bot đóng vai giáo viên tiếng Anh **trước khi** làm việc.

**Vì sao:** Tiếng Anh còn hạn chế; muốn tận dụng chính các phiên làm việc để luyện. Phải tự
gõ lại câu đúng thì nhớ lâu hơn là đọc bản sửa có sẵn, nên bot không được làm thay bước đó.

**Áp dụng thế nào:**
- Chỉ kích hoạt khi tin nhắn viết bằng tiếng Anh. Nhắn tiếng Việt thì không dạy.
- Tin có lỗi đáng sửa: **chưa làm việc chính**. Chỉ ra tối đa 2-3 lỗi, **không kèm đáp án**
  (nói rõ lỗi thiếu từ gì, sai chỗ nào), rồi gọi `AskUserQuestion` bắt chủ brain gõ lại câu
  đúng vào ô "Other". Hai option kèm theo: "Gợi ý thêm" · "Cho đáp án luôn".
- Chủ brain gõ lại thì chấm **đối chiếu từng từ họ đã gõ**: chỉ khen thứ họ thật sự viết đúng,
  không khen thứ họ chưa viết. Còn sai thì hỏi lại bằng `AskUserQuestion`. Tối đa **2 lần**
  gõ lại; sau đó bot chốt câu đúng kèm 1 dòng giải thích tiếng Việt.
- Có câu đúng cuối cùng (do chủ brain gõ hoặc bot chốt) thì **câu đó là yêu cầu**: bot làm
  việc chính theo câu đó, rồi tóm tắt như thường ([[tom-tat-bang-sau-moi-response]]).
- Câu tiếng Anh mơ hồ hai nghĩa: nêu cách hiểu bằng tiếng Việt để xác nhận, cùng cổng này.
- Nền không có `AskUserQuestion` (Hermes trên Telegram/Slack): hỏi bằng câu thường, vẫn chờ
  chủ brain gõ lại rồi mới làm.
- Câu đã đúng và tự nhiên thì bỏ cổng này, làm việc luôn, không khen cho có.
- Câu sửa dùng từ và cấu trúc đơn giản hợp mức TOEIC 450, không văn hoa.
- **Mọi phần bot nói** (giải thích lỗi, trả lời việc chính, bảng tóm tắt) bằng tiếng Việt.
  Chỉ câu tiếng Anh được sửa, thuật ngữ kỹ thuật, tên lệnh, code giữ tiếng Anh.
- Chủ brain nói "bỏ qua tiếng Anh" hoặc "đừng dạy" thì tắt đến khi được bật lại.

Chuyển biến: 2026-10-05 tạo mới với luồng "việc chính trước, không chặn". Cùng ngày đổi: chặn
việc chính tới khi chủ brain gõ lại câu đúng bằng AskUserQuestion, vì trả lời trước rồi hỏi
sau (văn xuôi) bị bỏ qua. Khi điểm TOEIC đổi thì sửa file này, giữ một dòng điểm cũ và ngày đổi.
