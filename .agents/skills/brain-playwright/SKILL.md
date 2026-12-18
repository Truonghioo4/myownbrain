---
name: brain-playwright
description: Lái trình duyệt và viết/chạy E2E cho app Shopify bằng playwright-cli — Shopify Admin nhúng, storefront widget, auth state có sẵn trong `private/`, báo pass/fail kèm bằng chứng. Dùng skill này thay cho claude-in-chrome cho mọi thao tác trình duyệt trên app và store Shopify. Vietnamese triggers - mở trang, click, điền form, chụp màn hình, test giao diện, test trên trình duyệt, chạy E2E, kiểm tra storefront, kiểm tra Shopify Admin. Use when the user asks to open a page, click, fill a form, screenshot, or run browser/UI/E2E tests. Not for browsing the public web or reading docs — that is claude-in-chrome.
allowed-tools: Read, Glob, Grep, Write, Edit, Bash(playwright-cli:*), Bash(npx:*), Bash(npm:*), Bash(get-keys:*)
---

# Playwright cho app Shopify

Hai việc dùng chung một bộ bẫy, nên ở chung một skill:

- **Lái trình duyệt tại chỗ** — `playwright-cli`: mở trang, click, snapshot, xem thử một luồng.
- **Bộ test E2E** — `@playwright/test` trong repo: chạy lại được, có report, có assertion.

Phần lớn app là Shopify app: admin nhúng trong iframe + widget storefront.

## Ngoại lệ bắt buộc nhớ: headless

`admin.shopify.com` có thể kẹt ở trang Cloudflare *"Just a moment…"*.

MyOwnBrain: đo 13/11/2026 — thứ bị chặn là **chuỗi User-Agent chứa `HeadlessChrome`**, không phải
chế độ headless. Shopify lúc có lúc không đưa traffic qua Cloudflare (header document có
`server: cloudflare` + `cf-ray`; lúc đi thẳng là `server: envoy`). Trong đợt đó UA `HeadlessChrome`
nhận 403 `cf-mitigated: challenge`, UA `Chrome/<ver>` nhận 200 kể cả khi headless. Vì vậy config có
`contextOptions.userAgent` = UA Chrome thường — **khi cập nhật `@playwright/cli` / Chrome for Testing lên version mới thì sửa số trong
`$BRAIN_ROOT/.playwright/cli.config.json`** — bản gốc duy nhất, `~/.playwright/cli.config.json` là symlink tới nó (đang là 160). Kẹt "Just a
moment…" thì đọc header trước: `cf-mitigated: challenge` = lỗi UA, không phải hỏng phiên.

Thử theo thứ tự này, dừng ở bước đầu tiên qua được:

1. **chromium `channel: 'chrome-for-testing'` + `args: ['--disable-blink-features=AutomationControlled']` +
   `userAgent` Chrome thường, headless.** Mặc định dùng Chrome for Testing (chuyển từ `channel: 'chrome'`
   ngày 01/12/2026 để tách khỏi Chrome hệ thống tự update; trước đó ngày 05/11/2026 bỏ Firefox,
   13/11/2026 thêm `userAgent`). Đo trên máy này ngày 05/11/2026 (Chrome 156): vào admin, mở app nhúng, mở
   Resource Picker đều qua. QA cũng đo qua App Proxy (chromium thường bị 429) và admin staging.
2. Cùng cấu hình bước 1 nhưng **headed**. Đã đo ngày 13/10/2026: trang product/order chặn cả
   chromium headless lẫn headed khi không có cờ, có cờ thì headed qua nhiều lần liền. Lùi xuống bước
   này thì nói lý do.

Firefox headless từng là bước đầu (qua ở ba vai ngày 24/09/2026); từ 05/11/2026 không dùng nữa.
`~/.playwright/cli.config.json` đã đổi sang cấu hình bước 1, bản Firefox cũ ở `cli.config.firefox.bak.json`.

**App nhúng chạy localhost** (`shopify app dev --use-localhost`): Chrome chặn admin.shopify.com gọi vào
localhost (`net::ERR_BLOCKED_BY_LOCAL_NETWORK_ACCESS_CHECKS`). Cấp quyền cho đúng origin admin:
`ctx.grantPermissions(['local-network-access'], { origin: 'https://admin.shopify.com' })`; config
playwright-cli **không** còn `contextOptions.permissions` (bỏ 18/12/2026, anh thôi làm Shopify) — cần thì
thêm lại `"permissions": ["local-network-access"]` vào `contextOptions`.

Storefront không dính, cứ headless.

## Bằng chứng do chính trình duyệt đọc nhầm
- **Phần tử ẩn vẫn có chữ.** Checkout Shopify luôn có sẵn một khối lỗi ẩn *"There was a problem with
  our checkout…"*. Theme Dawn render giỏ hai bản (`/cart` và cart-drawer bị ẩn ở tổ tiên cách 13
  cấp), nên banner bị nhân đôi. Đọc chữ thì lọc `isVisible()`, chụp full page trước khi kết luận.
  Đã từng log sai một bug vì đọc phải khối lỗi ẩn.
- **Storefront đo lịch thì ép `timezoneId: 'Asia/Ho_Chi_Minh'`**, và mỗi khách một context sạch (bỏ
  cookie `cart*` thừa từ storageState).
- **Mail test:** Gmail gộp mail cùng tiêu đề thành một hội thoại, gồm cả mail của shop khác. Tìm
  theo địa chỉ `+tag` đầy đủ, bấm mở hết hội thoại rồi lọc theo người nhận. Lấy link từ mail đầu
  hội thoại là lấy nhầm.

## Tra lệnh `playwright-cli`: đọc tài liệu của chính CLI

Cài sẵn trên máy (`npm i -g @playwright/cli`). Đây là **agent CLI** — điều khiển được từ terminal,
không phải chỉ mở cửa sổ:

    playwright-cli open https://admin.shopify.com/store/truong-store-2
    playwright-cli snapshot            # lấy ref của element
    playwright-cli find "Add product"  # tìm trong snapshot, như grep -C
    playwright-cli click e6
    playwright-cli fill e12 "Áo thun"
    playwright-cli close

Toàn bộ lệnh, cờ và 9 file reference (session, storage-state, tracing, video, mocking,
test-generation…) **do chính công cụ ship kèm**:

    ls "$(npm root -g)/@playwright/cli/node_modules/playwright-core/lib/tools/skills/playwright-cli"

Đọc thẳng ở đó, **đừng chép vào brain**. Bản sao từng nằm trong repo này đúng 4 ngày đã lệch 2 chỗ
so với CLI đang chạy: thiếu `recording-start`/`recording-stop`, và `tracing.md` ghi thư mục
`traces/` trong khi CLI thật tạo `.playwright-cli/traces/` — đi tìm trace theo bản chép là không
thấy. Tài liệu của công cụ đi theo version của công cụ; chép ra là tự tạo một nguồn sai.

Không thấy thư mục trên nghĩa là **chưa cài CLI**, không phải mất tài liệu — `npm i -g @playwright/cli`.

## Phiên đăng nhập

MyOwnBrain: 18/12/2026 anh chốt **không dùng `auth.json` nữa**. Config không còn `storageState`:
session thường (không `--profile`) mở ra sạch, không cookie. Đăng nhập chỉ đi qua profile, theo ba nhánh:

**Mỗi tài khoản một profile Chrome** ở `$BRAIN_ROOT/.playwright/profiles/<tk>/`, tên session trùng tên
thư mục. Bảng tài khoản: `.playwright/profiles/README.md`.

1. **Test đơn luồng → dùng thẳng profile.**

       playwright-cli -s=<tk> open --profile=$BRAIN_ROOT/.playwright/profiles/<tk> <url>
       playwright-cli -s=<tk> close

2. **Profile chưa có, hoặc mở ra thấy trang login → mở `--headed` để anh đăng nhập tay.** Không tự
   điền mật khẩu đăng nhập, không chờ đoán: báo anh, chờ anh xác nhận đã đăng nhập rồi mới `close`.
   Profile mới thì thêm một dòng vào bảng trong `.playwright/profiles/README.md`.

       playwright-cli -s=<tk> open --headed --profile=$BRAIN_ROOT/.playwright/profiles/<tk> <url-login>

3. **Test đa luồng → lấy storageState từ profile ngay trước khi chạy, rồi nạp vào từng luồng.** Một
   profile chỉ mở được ở một session, nên các luồng song song phải là session thường nạp cùng file state:

       S=$BRAIN_ROOT/private/auth-<tk>.json
       playwright-cli -s=<tk> open --profile=$BRAIN_ROOT/.playwright/profiles/<tk> <url>   # kiểm còn đăng nhập
       playwright-cli -s=<tk> state-save "$S" && chmod 600 "$S" && jq -e . "$S" >/dev/null   # daemon ghi 644
       jq '.cookies|length' "$S"                                                     # 0 = profile đã đăng xuất → nhánh 2
       playwright-cli -s=<tk> close                                                  # nhả profile
       playwright-cli -s=<tk>-1 open <url> && playwright-cli -s=<tk>-1 state-load "$S"   # luồng 1
       playwright-cli -s=<tk>-2 open <url> && playwright-cli -s=<tk>-2 state-load "$S"   # luồng 2 …
       # xong: đóng các session rồi rm -f "$S"

   Bộ E2E `@playwright/test` chạy song song thì trỏ `use.storageState` vào cùng file đó. File nằm trong
   `private/` (gitignore, path **tuyệt đối**), chỉ sống trong một lần chạy — xoá khi xong, lần sau xuất lại.

- Profile tự lưu cookie vừa xoay vòng, còn file state thì không: Shopify Admin giữ phiên ở cookie
  `_merchant_essential`, giá trị đổi và hạn được đẩy lùi sau mỗi lần dùng (đo 13/11/2026), nên file
  state chụp lần trước cũ đi ngay sau phiên kế tiếp. Đó là lý do file state chỉ xuất ngay trước khi dùng.
- Nhiều tài khoản mở cùng lúc được; **một profile chỉ một session** — session thứ hai báo
  `Browser is already in use`.
- Profile **không** nạp storageState từ config (đo: profile mới có 0 cookie).
- Không dùng `--persistent`: cũng là profile nhưng thư mục nằm trong
  `~/Library/Caches/ms-playwright/daemon/…`, dễ bị dọn và khó tìm.
- MyOwnBrain: 14/11/2026 — **đừng mở profile này bằng Chrome thường** (`open -na "Google Chrome"
  --user-data-dir=…`) khi thiếu `--use-mock-keychain --password-store=basic` ngay từ lần mở đầu:
  Chrome xoá hết cookie không giải mã được, mất cả phiên Shopify lẫn Google của profile.

**Hai loại mật khẩu, đừng gộp làm một.**

`private/keys.json` **không có** email/mật khẩu đăng nhập **Admin** — gặp trang login Admin thì để user đăng
nhập tay trong session profile của tài khoản đó.

`private/keys.json` **có** mật khẩu **Password protection của storefront**, key `<nhóm>.storefront_password`
(nhóm nào ứng với store nào: skill `brain-secrets`). Gặp cổng này thì tự lấy và tự điền, không
bắt user làm tay:

    PW=$(get-keys shopify_booking.storefront_password) || exit 1

Cổng này có **hai giao diện khác nhau tuỳ đường đi tới** — đã verify cả hai trên `truong-store-2`:

| Tới bằng cách nào | Thấy gì | Làm gì |
|---|---|---|
| Vào `/` khi **không** có cookie → bị redirect sang `/password` | Form hiện thẳng: ô *"Enter store password"* + nút *Enter* | `fill` rồi click *Enter* |
| Điều hướng **thẳng** tới `/password` khi **đang có** cookie | Trang coming-soon, ô nhập bị ẩn, chỉ có nút *"Enter using password"* ở footer | Click nút đó trước → hiện dialog *Enter password* + nút *Submit* |

Đừng ghim cứng một bộ locator cho cả hai — `snapshot` rồi mới quyết. Qua cổng thì URL rời
`/password`; dùng chính điều đó làm assertion.

⚠ `playwright-cli` ghi snapshot/trace/video vào `.playwright-cli/` và `~/.playwright/out/`, mà
`redactSecrets` đang tắt — giá trị điền vào form nằm lại trong artifact ở **dạng thô**.

Toàn bộ bẫy của `storageState` và của file config (đường dẫn tương đối resolve theo cwd, config
xếp chồng, `saveSession` không lưu state, `config-print` in kèm markdown):
`${CLAUDE_PROJECT_DIR}/.claude/skills/brain-playwright/references/auth-state.md`.

## Khi nhận task test một app

1. Xác định **repo** và **URL cần test** (thường là staging). Task không nói rõ URL hay luồng →
   **hỏi lại trước khi code**, đừng chọn bừa một luồng.
2. `cd` vào repo.
3. Cần app chạy **local** (không phải staging) → dùng `brain-run-shopify-app`, đừng tự `yarn dev`.

## Nếu repo CHƯA có Playwright — scaffold

- `yarn add -D @playwright/test` (repo app dùng yarn).
- `npx playwright install chromium` — chỉ chromium cho nhẹ.
- Tạo `playwright.config.ts`: `use.headless = true` · `baseURL` = URL staging từ task ·
  `reporter = [["list"], ["html", {open: "never"}]]` · `retries: 1` ·
  `screenshot: "only-on-failure"` · `trace: "on-first-retry"`.
- Đặt test ở thư mục `e2e/`. **Không đụng jest config sẵn có** của repo.

## Viết test

- Ưu tiên luồng **public/storefront** trước — admin nhúng cần OAuth, khó tự động hơn nhiều.
  Cần đăng nhập admin thì `use.storageState` = `private/auth-<tk>.json` xuất từ profile ngay trước
  khi chạy, xoá khi xong (§Phiên đăng nhập, nhánh 3) — đừng viết bước login vào test.
  Với app booking: khách đặt lịch trên product page (chọn service → chọn ngày → chọn slot → điền
  form → submit → thấy xác nhận).
- App nhúng nằm trong iframe, phải vào frame mới click được:
  `page.frameLocator("iframe#app-iframe").getByRole("button", {name: "Create"})`.
- **Page Object**: tách locator khỏi hành động.
- **Không `waitForTimeout`** — chờ theo điều kiện, không chờ theo đồng hồ.
- Locator theo thứ tự ưu tiên: `getByRole` > `getByLabel` > text > CSS. Tránh selector giòn bám
  cấu trúc DOM.
- Mỗi bước quan trọng ít nhất **một hard assertion**. Không `console.log` thay cho assertion.

## Chạy

`PLAYWRIGHT_HTML_OPEN=never npx playwright test` — headless mặc định, không mở UI mode.
Lỗi mạng hoặc timeout do IP datacenter thì báo lại, đừng kết luận là app hỏng.

## Báo cáo — bắt buộc

- Số test **PASS / FAIL**, tên test fail + lý do chính (1-2 dòng mỗi cái).
- Đường dẫn HTML report và ảnh chụp lúc fail (`playwright-report/`, `test-results/`).
- **Chỉ ghi "đã chạy N lần, pass X%" khi thật sự chạy được.** Không chạy được thì ghi
  `Stability: chưa verify — cần chạy tay`. Không bịa con số.
- Không commit/push trừ khi task yêu cầu rõ.
