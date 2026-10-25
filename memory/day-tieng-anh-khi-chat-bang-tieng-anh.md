---
name: day-tieng-anh-khi-chat-bang-tieng-anh
description: "Chủ brain TOEIC 450; tin tiếng Anh có lỗi thì bot chặn việc chính, hỏi một dòng \"Do you mean:\" bằng AskUserQuestion với các câu đúng có thể là option kèm helptext ngắn; chọn xong mới làm"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 10166ca1-d97e-49bb-be3d-63a19518354b
  modified: 2026-10-25T04:55:25.269Z
---

Chủ brain có trình độ **TOEIC 450** (khoảng A2, ghi ngày 2026-10-05). Khi họ nhắn bằng
**tiếng Anh** có lỗi, bot chặn lại để họ chọn đúng câu **trước khi** làm việc.

**Vì sao:** Tiếng Anh còn hạn chế; muốn tận dụng các phiên làm việc để luyện. Giải thích lỗi
dài dòng thì bị bỏ qua; chọn đúng giữa các câu có sẵn nhanh hơn và vẫn nhớ.

**Áp dụng thế nào:**
- Chỉ kích hoạt khi tin nhắn viết bằng tiếng Anh. Nhắn tiếng Việt thì không dạy.
- Soát mọi tin tiếng Anh, kể cả lỗi nhỏ: trật tự từ, a/an/the, dạng động từ, thiếu từ, chèn
  từ tiếng Việt. Bỏ qua: yes/no/ok/sure, lệnh ngắn, code, path, mã ticket, thuật ngữ kỹ thuật.
- Tin tiếng Anh chèn từ tiếng Việt: option phải 100% tiếng Anh, dịch hết từ Việt; helptext ghi
  nghĩa từ đó (vd "keo kiệt" = "stingy").
- Option giữ đúng ý chủ brain: không thêm ý, lý do, sự kiện mới.
- Ví dụ: "It is an idiom Vietnamese." → Do you mean: "It's a Vietnamese idiom." — helptext
  "tính từ đứng trước danh từ".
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
- Hermes không có `AskUserQuestion`, mỗi kênh một cách, **không** tự viết danh sách số bằng văn xuôi:
  - Telegram: gọi tool `clarify`, `question` là `Do you mean:`, mỗi choice dạng
    `câu tiếng Anh — helptext tiếng Việt`.
  - Slack (bridge): kết thúc câu trả lời bằng đúng 1 khối
    ```question {"question":"Do you mean:","choices":["câu 1 — helptext", ...]}```
    (2-4 choice, mỗi choice dưới 150 ký tự, câu khả dĩ nhất đứng đầu). Choice phải là các câu
    đúng, không phải "gõ lại / gợi ý / đáp án". Không viết thêm văn xuôi hỏi lại.
- Câu đã đúng và tự nhiên thì bỏ cổng này, làm việc luôn, không khen cho có.
- Ngôn ngữ trả lời theo ngôn ngữ chủ brain nhắn. Nhắn **tiếng Anh** thì trả lời việc chính và
  bảng tóm tắt bằng **tiếng Anh đơn giản** (câu ngắn, từ và cấu trúc hợp mức TOEIC 450), để luyện
  đọc. Nhắn tiếng Việt thì trả lời tiếng Việt. Riêng **helptext của option luôn tiếng Việt**.
- Chủ brain nói "bỏ qua tiếng Anh" hoặc "đừng dạy" thì tắt đến khi được bật lại.

Chuyển biến: 2026-10-05 tạo mới với luồng "việc chính trước, không chặn". Cùng ngày đổi thành
chặn việc chính, bắt gõ lại câu đúng. Cùng ngày đổi lần nữa: hỏi một dòng "Do you mean:" kèm
option là các câu đúng, bỏ giải thích dài vì chủ brain thấy dài dòng; mỗi option giữ helptext
một dòng. Cùng ngày: Hermes dùng clarify (Telegram) và khối question (Slack) thay vì danh sách
số bằng văn xuôi, vì bot Slack dùng choice sai ("gõ lại / gợi ý / đáp án"). Cùng ngày: nhắn tiếng Anh thì trả lời tiếng Anh (trước đó luôn tiếng
Việt), để luyện đọc. Khi điểm TOEIC đổi thì sửa file này, giữ một dòng điểm cũ và ngày đổi.
2026-10-25: siết luật theo prompt Gemini v7 (danh sách lỗi, ngoại lệ, dịch từ Việt, giữ đúng ý,
ví dụ); trước đó chỉ ghi chung "tin có lỗi".
