---
name: brain-playwright
description: Lái trình duyệt và viết/chạy E2E bằng playwright-cli theo cách của brain — config một file, chạy nền, đăng nhập qua profile Chrome theo tài khoản, chạy song song nhiều luồng, báo pass/fail kèm bằng chứng. Lớp mỏng trên skill playwright-cli chính chủ. Vietnamese triggers - mở trang, click, điền form, chụp màn hình, test giao diện, test trên trình duyệt, chạy E2E, đăng nhập trình duyệt, mở profile. Use when the user asks to open a page, click, fill a form, screenshot, log in a browser profile, or run browser/UI/E2E tests. Not for reading docs or browsing to answer a question — use web-fetch for that.
allowed-tools: Read, Glob, Grep, Write, Edit, Bash(playwright-cli:*), Bash(npx:*), Bash(npm:*), Bash(get-keys:*)
---

# Playwright trong brain

Skill này chỉ giữ thứ **riêng của brain**: config, chạy nền, đăng nhập, bẫy đã đo, quy ước E2E.
Lệnh, cờ và cách dùng `playwright-cli` thì đọc **skill chính chủ** ship kèm CLI:

```bash
D="$(npm root -g)/@playwright/cli/node_modules/playwright-core/lib/tools/skills/playwright-cli"
cat "$D/SKILL.md"; ls "$D/references"   # session, storage-state, tracing, video, mocking, test-generation…
```

**Đừng chép tài liệu đó vào brain.** Bản chép từng nằm ở đây đúng 4 ngày đã lệch CLI hai chỗ (thiếu
`recording-start/stop`, sai thư mục trace). Không thấy thư mục trên = chưa cài CLI: `npm i -g @playwright/cli`.

## Quick start

```bash
P=$BRAIN_ROOT/.playwright/profiles
playwright-cli open https://example.com            # session thường: sạch, không cookie
playwright-cli snapshot                            # lấy ref rồi click/fill theo ref
playwright-cli close

playwright-cli -s=<tk> open --profile=$P/<tk> <url>   # cần đăng nhập: mở profile của tài khoản
playwright-cli -s=<tk> close
```

## Config

Một file duy nhất: `$BRAIN_ROOT/.playwright/cli.config.json` (track trong git). `~/.playwright/cli.config.json`
là symlink tới nó, `install.sh` tạo. Chỉ khai thứ khác mặc định của CLI:

- `browserName: chromium` + `channel: chrome-for-testing` — **phải đi cặp**: thiếu `browserName` thì CLI xoá
  `channel` và âm thầm chạy Chrome hệ thống.
- `userAgent` Chrome thường (đang là **160**) — xem §Chạy nền. Cập nhật CLI kéo theo bản Chrome for Testing
  mới thì sửa số này ở đúng file trên, rồi `playwright-cli install-browser chromium`.
- viewport 1440×900, timeout navigation 90s / action 15s.

Bẫy của config và file state (đường dẫn tương đối theo cwd, config xếp chồng, `saveSession`…):
`references/auth-state.md`.

## Chạy nền

Mặc định chạy nền (headless), không bật cửa sổ. Chỉ thêm `--headed` cho đúng lần chạy đó khi:

1. cần anh **đăng nhập tay** (§Phiên đăng nhập, nhánh 2), hoặc
2. trang vẫn kẹt sau khi đã đọc header (dưới đây) — lùi xuống headed thì nói lý do.

Đừng sửa config về `headless: false` để né một lần chạy.

**Kẹt trang Cloudflare *"Just a moment…"*: đọc header trước.** Đo 13/11/2026: thứ bị chặn là **chuỗi UA
chứa `HeadlessChrome`**, không phải chế độ headless — UA đó nhận 403 `cf-mitigated: challenge`, UA
`Chrome/<ver>` nhận 200 kể cả khi chạy nền. Vì thế config ghim `userAgent`. Thấy `cf-mitigated: challenge` =
lỗi UA (UA lệch hoặc thiếu), không phải hỏng phiên. Cờ `--disable-blink-features=AutomationControlled` CLI
tự thêm cho chromium (`navigator.webdriver = false`).

## Phiên đăng nhập

Không dùng `auth.json` (bỏ 18/12/2026). Session thường mở ra sạch; đăng nhập chỉ đi qua **profile Chrome theo
tài khoản** ở `$BRAIN_ROOT/.playwright/profiles/<tk>/` (tên session = tên thư mục, bảng tài khoản trong
`README.md` cùng thư mục). Ba nhánh:

1. **Đơn luồng → dùng thẳng profile** (lệnh ở Quick start).
2. **Profile chưa có, hoặc mở ra gặp trang đăng nhập → mở `--headed` để anh đăng nhập tay.** Không tự điền mật
   khẩu tài khoản, không đoán: báo anh, chờ anh xác nhận rồi mới `close`. Profile mới thì thêm dòng vào bảng.

       playwright-cli -s=<tk> open --headed --profile=$P/<tk> <url-đăng-nhập>

3. **Đa luồng → xuất storageState từ profile ngay trước khi chạy, mỗi luồng nạp lại.** Một profile chỉ mở được ở
   một session, nên các luồng song song là session thường cùng nạp một file state:

       S=$BRAIN_ROOT/private/auth-<tk>.json
       playwright-cli -s=<tk> open --profile=$P/<tk> <url>                         # kiểm còn đăng nhập
       playwright-cli -s=<tk> state-save "$S" && chmod 600 "$S" && jq -e . "$S" >/dev/null   # daemon ghi 644
       jq '.cookies|length' "$S"                                                   # 0 = đã đăng xuất → nhánh 2
       playwright-cli -s=<tk> close                                                # nhả profile
       playwright-cli -s=<tk>-1 open <url> && playwright-cli -s=<tk>-1 state-load "$S"   # luồng 1, 2…
       # xong: đóng các session rồi rm -f "$S"

   Bộ E2E chạy song song thì `use.storageState` trỏ vào cùng file. File chỉ sống trong một lần chạy.

- **File state cũ đi ngay, profile thì không.** Đo 13/11/2026: cookie phiên của trang admin đổi giá trị và lùi
  hạn sau mỗi lần dùng; profile tự lưu bản mới nhất, file state chụp trước đó chết sau phiên kế tiếp. Hạn ghi
  trên cookie không nói phiên còn sống.
- Nhiều tài khoản mở cùng lúc được; **một profile một session** (session thứ hai báo `Browser is already in use`).
- Profile **không** nạp storageState từ config. Không dùng `--persistent`: thư mục nằm trong cache của
  Playwright, dễ bị dọn.
- **Đừng mở profile bằng Chrome thường** (`open -na "Google Chrome" --user-data-dir=…`): Chrome không giải mã được
  cookie của mock keychain và xoá sạch phiên.

**Hai loại mật khẩu, đừng gộp:** mật khẩu **tài khoản** không nằm trong `private/keys.json` — luôn để anh đăng
nhập tay (nhánh 2). Mật khẩu **cổng chung** của một trang (password protection, basic auth) mà `keys.json` có
key thì tự lấy bằng `get-keys` và tự điền. Cổng có thể hiện khác nhau tuỳ đường đi tới — `snapshot` rồi mới
chọn locator, đừng ghim cứng; qua cổng thì URL đổi, dùng chính điều đó làm assertion.

⚠ CLI ghi snapshot/trace/video vào `.playwright-cli/` và `~/.playwright/out/` ở dạng thô (`redactSecrets` tắt):
giá trị điền vào form nằm lại trong artifact.

## Bằng chứng do trình duyệt đọc nhầm

- **Phần tử ẩn vẫn có chữ.** Trang hay render sẵn khối lỗi ẩn, hoặc render một khối hai lần (một bản bị ẩn ở tổ
  tiên xa). Đọc chữ thì lọc `isVisible()`, chụp full page trước khi kết luận — đã từng log sai bug vì đọc phải
  khối lỗi ẩn.
- **Đo thứ phụ thuộc giờ** thì ép `timezoneId: 'Asia/Ho_Chi_Minh'`, mỗi người dùng giả một context sạch.
- **Mail test qua Gmail:** Gmail gộp mail cùng tiêu đề thành một hội thoại. Tìm theo địa chỉ `+tag` đầy đủ, mở
  hết hội thoại rồi lọc theo người nhận — lấy link từ mail đầu hội thoại là lấy nhầm.

## Test E2E trong repo

**Trước khi code:** xác định repo và URL cần test. Task không nói rõ URL hay luồng → **hỏi lại**, đừng chọn bừa.

**Repo chưa có Playwright:** thêm `@playwright/test` bằng package manager sẵn có của repo; cài trình duyệt bằng
`npx playwright install chromium`. `playwright.config.ts`: `use.headless = true` · `baseURL` từ task ·
`reporter = [["list"], ["html", {open: "never"}]]` · `retries: 1` · `screenshot: "only-on-failure"` ·
`trace: "on-first-retry"`. Test ở `e2e/`. Không đụng config test sẵn có (jest, vitest…).

**Viết test:**

- Không viết bước đăng nhập vào test — cần đăng nhập thì `use.storageState` từ nhánh 3.
- Page Object: tách locator khỏi hành động. Locator theo thứ tự `getByRole` > `getByLabel` > text > CSS.
- Nội dung trong iframe phải vào frame trước (`page.frameLocator(...)`).
- Không `waitForTimeout` — chờ theo điều kiện. Mỗi bước quan trọng ít nhất một hard assertion, không dùng
  `console.log` thay assertion.

**Chạy:** `PLAYWRIGHT_HTML_OPEN=never npx playwright test`. Lỗi mạng hoặc timeout do môi trường thì báo lại,
đừng kết luận là app hỏng.

## Báo cáo — bắt buộc

- Số test **PASS / FAIL**; test fail kèm lý do chính (1–2 dòng).
- Đường dẫn HTML report và ảnh lúc fail (`playwright-report/`, `test-results/`).
- **Chỉ ghi "đã chạy N lần, pass X%" khi thật sự chạy.** Không chạy được thì ghi `Stability: chưa verify — cần
  chạy tay`. Không bịa con số.
- Không commit/push trừ khi task yêu cầu rõ.
