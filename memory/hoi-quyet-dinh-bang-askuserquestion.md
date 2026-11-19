---
name: hoi-quyet-dinh-bang-askuserquestion
description: "Mọi điểm cần chủ brain quyết phải hỏi bằng AskUserQuestion, từng câu một; mỗi câu đưa 3–4 option thật"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 0909904c-4fee-4560-b7a2-3f92c1a60e9b
  modified: 2026-11-19T04:41:36.809Z
---

Chỗ nào cần chủ brain quyết thì hỏi bằng **`AskUserQuestion`**, không gài câu hỏi vào
văn xuôi cuối response, và hỏi **từng câu một**.

**Vì sao:** Chủ brain nêu ngày 2026-09-25, sau khi hai câu hỏi liên tiếp của một phiên
`brain:fix` (cắt verify UI · đọc ticket hay không) bị chìm trong văn xuôi và **không được
trả lời**, khiến công việc treo trong khi vẫn có agent chạy. Câu hỏi dạng văn xuôi đòi
người đọc tự nhận ra rằng mình đang bị hỏi, còn `AskUserQuestion` thì dựng lựa chọn
thành một cổng thật — thấy ngay và bấm được. Ngày 2026-11-19 chủ brain nói thêm: "cái nào
cần anh chốt thì hỏi anh từng câu".

**Áp dụng thế nào:** Mỗi lần gọi `AskUserQuestion` chỉ **một câu**; có trả lời rồi mới hỏi
câu kế, và câu kế được chỉnh theo câu trả lời trước. Xếp câu quan trọng nhất lên đầu.
Mỗi option ghi rõ **đánh đổi**, đặt khuyến nghị lên đầu kèm chữ "(khuyến nghị)". Trước khi
hỏi, tự tra những gì tra được (code, cấu hình) để câu hỏi dựa trên dữ kiện. Việc nào không
phụ thuộc câu trả lời thì **làm trước**, đừng đứng chờ.

**Số option mỗi câu:** đưa **3–4 option** (tool tối đa 4, ô "Other" tự có thêm). Ngoài cặp
duyệt/bỏ, thêm biến thể cho kết quả thật sự khác: duyệt một phần, duyệt kèm chỉnh nhỏ đã
soạn sẵn, cách làm khác, để sau. Câu tưởng chỉ có/không cũng tìm biến thể, vd ghi
Workspace cho 3 task: ghi cả · chỉ task A · chỉ task B, C · bỏ. Không độn option vô nghĩa
cho đủ số.
Chuyển biến: trước 2026-11-02 memory này chỉ quy định *hỏi bằng tool*; ngày 2026-11-02 chủ
brain góp ý các câu confirm "hơi ít option mỗi câu" (thường 2–3), nên thêm mục số option.
Trước 2026-11-19 memory này bảo gom mọi điểm hỏi **một lượt** (tối đa 4 câu, theo luật
hỏi-một-lần của `flow` bước 1); ngày 2026-11-19 đổi sang hỏi **từng câu một** theo lời chủ brain.

Liên kết: [[tom-tat-bang-sau-moi-response]] — cùng nhóm luật về cách trình kết quả cho
chủ brain.
