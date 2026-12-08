---
name: hoi-muc-truoc-khi-giao-bot
description: Giao việc mới cho bot Orca (ticket mới hay yêu cầu mới trong ticket đang làm) thì hỏi anh mức low/medium/high trước khi gửi thư
metadata:
  type: feedback
---

Mỗi lần giao việc mới cho bot Orca (ticket mới, hay yêu cầu mới trong ticket đang làm), hỏi anh
mức `low` / `medium` / `high` bằng `AskUserQuestion` trước khi gửi thư. Thư giao ghi `Level:` anh
chốt; không để bot tự chọn cỡ, không tự lấy lại mức cũ.

**Vì sao:** 08/12/2026, ở một ticket onboarding: anh đã chốt low cho phần merge master + Polaris 2.0. Khi anh thêm
yêu cầu "onboarding bắt buộc tới Finish/Skip", điều phối giao Momoi kèm câu "Pick the size and
propose a Level", Momoi tự chọn high và viết 4 file trên Opus xhigh, chạy lâu. Anh: "cần phải hỏi
lại anh mới đúng".

**Áp dụng thế nào:** trước `orca orchestration send` giao việc có viết docs hoặc code, hỏi một câu
`AskUserQuestion` về mức (option kèm đánh đổi: low = Aomine tự code/test; medium = thêm Midorima,
Akashi một vòng; high = đủ bước). Có trả lời mới gửi, thư ghi `Level:` đúng chữ anh chọn. Xem
[[hoi-quyet-dinh-bang-askuserquestion]], [[bot-orca-dung-tieng-anh]].
