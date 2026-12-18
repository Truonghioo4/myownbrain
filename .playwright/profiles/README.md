# .playwright/profiles/ — profile Chrome cho playwright-cli

Mỗi tài khoản một profile Chrome; tên thư mục là tên session. Profile tự lưu cookie nên mở lại là còn đăng
nhập. Đây là nguồn đăng nhập duy nhất của brain — không dùng `auth.json`.

> Thư mục profile bị `.gitignore` chặn: cookie trong đó đọc lại được (Playwright dùng mock keychain). Chỉ file
> này được track — đừng ghi mật khẩu hay token vào đây.

## Dùng

```bash
P=$BRAIN_ROOT/.playwright/profiles

# Mở profile (chạy nền); một profile chỉ mở được ở một session
playwright-cli -s=<tk> open --profile=$P/<tk> <url>
playwright-cli -s=<tk> close

# Profile mới, hoặc mở ra gặp trang đăng nhập: mở có cửa sổ, đăng nhập tay, rồi close
playwright-cli -s=<tk> open --headed --profile=$P/<tk> <url-đăng-nhập>
```

Thêm tài khoản: mở `--headed` như trên, đăng nhập, `close`, rồi thêm một dòng vào bảng dưới.

Cần chạy song song nhiều luồng cùng một tài khoản: xuất storageState từ profile ra `private/auth-<tk>.json`
ngay trước khi chạy, mỗi luồng `state-load` file đó, xong thì xoá — các bước ở
`.agents/skills/brain-playwright/SKILL.md` §Phiên đăng nhập.

**Đừng mở profile bằng Chrome thường** (`open -na "Google Chrome" --user-data-dir=…`): Chrome không giải mã
được cookie của mock keychain và xoá sạch phiên đăng nhập.

## Tài khoản

| Profile (= tên session) | Tài khoản |
|---|---|
| dinhtruonghioo4 | dinhtruonghioo4@gmail.com |
| nguyendinhtruong10a6 | nguyendinhtruong10a6@gmail.com |
