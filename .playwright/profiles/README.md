# Profile Chrome cho playwright-cli

Mỗi tài khoản một profile Chrome, tên thư mục = tên session. Profile tự lưu cookie nên mở lại là
còn đăng nhập. Thư mục profile bị `.gitignore` chặn (chứa cookie đọc lại được); chỉ file này được track.

Mở: `playwright-cli -s=<tk> open --profile=$BRAIN_ROOT/.playwright/profiles/<tk> <url>` (một profile một session).

Thêm tài khoản: mở `--headed`, đăng nhập tay, `close`, rồi thêm một dòng vào bảng dưới.

| Profile (= tên session) | Tài khoản | Đã đăng nhập vào | Trạng thái |
|---|---|---|---|
| dinhtruonghioo4 | dinhtruonghioo4@gmail.com | Google; Shopify Admin (store `app-test-1111231267`, từ thời làm app Shopify) | đã đăng xuất: 0 cookie từ 28/11/2026 (đo 18/12/2026) |
| nguyendinhtruong10a6 | nguyendinhtruong10a6@gmail.com | Google; Shopify Admin (store `mlem-aeag4aat`, từ thời làm app Shopify) | đã đăng xuất: 0 cookie từ 28/11/2026 (đo 18/12/2026) |
