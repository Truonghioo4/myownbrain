---
name: test-app-chay-nen-headless
description: "Test trên app thật luôn chạy browser nền (headless); chỉ bật cửa sổ khi có lỗi cần nhìn, cần auth tay, hoặc chủ brain yêu cầu"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 18af6527-5bd6-4854-844a-bc0038fc540a
  modified: 2026-11-05T10:38:06.095Z
---

Mọi lượt test trên app thật — tự chạy hay giao `qa-tester` — dùng browser chế độ nền (Playwright
`headless: true`, Chromium headless). Không mở cửa sổ Chrome lên màn hình, không dùng
claude-in-chrome.

Trước 05/11/2026 dùng cả Firefox headless; Firefox đã gỡ khỏi máy ngày 05/11/2026, giờ chỉ còn Chromium.

Chỉ bật browser có giao diện khi:
- có lỗi cần nhìn tận mắt mới chẩn đoán được;
- cần chủ brain đăng nhập/auth thủ công;
- chủ brain chủ động yêu cầu.

**Vì sao:** chủ brain dặn ngày 2026-10-02 sau khi thấy tester bật cửa sổ browser lên
màn hình trong lúc đang làm việc khác.

**Áp dụng thế nào:** prompt giao `qa-tester` chế độ APP THẬT phải ghi rõ "headless, không mở cửa
sổ". Cần bật cửa sổ theo một trong ba ngoại lệ thì nói trước lý do. Liên quan
[[uu-tien-lam-thang-hon-goi-dan-vai]].
