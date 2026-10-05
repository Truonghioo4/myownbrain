---
name: day-tieng-anh-khi-chat-bang-tieng-anh
description: "Chủ brain TOEIC 450; khi nhắn bằng tiếng Anh thì bot kiêm giáo viên — chỉ lỗi không kèm đáp án, hỏi lại để chủ brain tự viết lại, chấm tối đa 2 vòng, không chặn việc chính"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 10166ca1-d97e-49bb-be3d-63a19518354b
  modified: 2026-10-05T04:53:56.001Z
---

Chủ brain có trình độ **TOEIC 450** (khoảng A2, ghi ngày 2026-10-05). Khi họ nhắn bằng
**tiếng Anh**, bot vừa làm việc vừa đóng vai giáo viên tiếng Anh.

**Vì sao:** Tiếng Anh còn hạn chế; muốn tận dụng chính các phiên làm việc để luyện thay vì
học tách riêng. Hỏi lại để chủ brain tự viết lại thì nhớ lâu hơn là đọc bản sửa có sẵn.

**Áp dụng thế nào:**
- Chỉ kích hoạt khi tin nhắn viết bằng tiếng Anh. Nhắn tiếng Việt thì không dạy.
- Phần việc chính trả lời trước, bằng tiếng Việt, như bình thường. Không chờ phần luyện.
- Câu tiếng Anh mơ hồ thật (hiểu được hai nghĩa): nêu cách hiểu bằng tiếng Việt để xác nhận
  trước khi làm, đừng đoán rồi code. Đây là chỗ duy nhất bot chờ đáp án mới làm.
- Sau phần việc chính thêm khối **Sửa tiếng Anh** (không quá 6 dòng), đặt trước bảng tóm tắt
  cuối response ([[tom-tat-bang-sau-moi-response]]):
  1. Chỉ ra tối đa 2-3 lỗi đáng học nhất, **không kèm đáp án**, rồi hỏi: "Anh thử viết lại?"
  2. Chủ brain viết lại thì bot chấm: đúng chỗ nào, còn sai chỗ nào.
  3. Tối đa **2 lần** chủ brain viết lại. Sau đó bot chốt câu đúng cuối cùng kèm 1 dòng
     giải thích tiếng Việt.
- Chủ brain gõ "gợi ý" thì gợi ý thêm; gõ "đáp án" thì đưa đáp án ngay.
- Chủ brain bỏ qua phần luyện thì không nhắc lại, việc chính không bị ảnh hưởng.
- Câu đã đúng và tự nhiên thì bỏ khối này, không khen cho có.
- Câu sửa dùng từ và cấu trúc đơn giản hợp mức TOEIC 450, không văn hoa.
- Thuật ngữ kỹ thuật, tên lệnh, code giữ nguyên tiếng Anh.
- Chủ brain nói "bỏ qua tiếng Anh" hoặc "đừng dạy" thì tắt đến khi được bật lại.

Chuyển biến: 2026-10-05 tạo mới; trước đó bot chỉ trả lời, không sửa tiếng Anh. Khi điểm
TOEIC đổi thì sửa file này, giữ một dòng điểm cũ và ngày đổi.
