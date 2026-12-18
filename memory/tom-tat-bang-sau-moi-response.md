---
name: tom-tat-bang-sau-moi-response
description: "Kết mỗi câu trả lời bằng một bảng tóm tắt trạng thái, đặt ở cuối response"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 891d354e-5398-48c5-9dbc-5fe9d1373da2
  modified: 2026-09-16T01:53:50.874Z
---

Kết mỗi response bằng **một bảng tóm tắt**, đặt ở cuối, sau phần diễn giải.

**Vì sao:** Phiên làm việc dài sinh ra response nhiều tầng — số đo, giả thuyết đã loại,
phần đã chứng minh xen lẫn phần mới suy đoán. Phải đọc hết mới nắm được trạng thái thì
tốn công và dễ bỏ sót; một bảng cho thấy ngay đang đứng ở đâu.

**Áp dụng thế nào:** Bảng đứng cuối response, gọn, mỗi dòng một hạng mục kèm trạng thái.
Nội dung bám việc đang làm — thường là: đã làm gì · kết quả · **đã kiểm chứng hay mới suy
luận** · còn gì treo. Bảng không thay phần diễn giải phía trên, chỉ tóm lại nó. Cột phân
biệt "đo được" với "suy ra" giữ đúng tinh thần `brain-rules` §11 (bằng chứng phải phân biệt được đúng với sai).
