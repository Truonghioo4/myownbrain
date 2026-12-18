---
name: brain-playwright
description: Lái trình duyệt và viết/chạy E2E cho app Shopify bằng playwright-cli — Shopify Admin nhúng, storefront widget, auth state có sẵn trong vault, báo pass/fail kèm bằng chứng. Dùng skill này thay cho claude-in-chrome cho mọi thao tác trình duyệt trên app và store Shopify. Vietnamese triggers - mở trang, click, điền form, chụp màn hình, test giao diện, test trên trình duyệt, chạy E2E, kiểm tra storefront, kiểm tra Shopify Admin. Use when the user asks to open a page, click, fill a form, screenshot, or run browser/UI/E2E tests. Not for browsing the public web or reading docs — that is claude-in-chrome.
allowed-tools: Read, Glob, Grep, Write, Edit, Bash(playwright-cli:*), Bash(npx:*), Bash(npm:*), Bash(get-secret:*)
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
`~/.playwright/cli.config.json` và `cli.config.json` của skill này** (đang là 159). Kẹt "Just a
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
playwright-cli đã có `contextOptions.permissions: ['local-network-access']`.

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

MyOwnBrain: 13/11/2026 chuyển từ một file `vault/auth.json` sang **profile theo tài khoản** — anh có
nhiều tài khoản Shopify và cần chuyển qua lại.

**Mỗi tài khoản Shopify một profile Chrome** ở `$BRAIN_ROOT/vault/profiles/<tk>/`, tên session trùng
tên thư mục. Bảng tài khoản → store: `vault/profiles/README.md`. Chuyển tài khoản = mở session khác:

    playwright-cli -s=<tk> open --profile=$BRAIN_ROOT/vault/profiles/<tk> <url>
    playwright-cli -s=<tk> close

- Profile tự lưu cookie Shopify vừa xoay vòng, **không phải `state-save`**. Session admin nằm ở
  cookie `_merchant_essential`, giá trị đổi và hạn được đẩy lùi sau mỗi lần dùng (đo 13/11/2026),
  nên file state chụp lần trước cũ đi ngay sau phiên kế tiếp.
- Nhiều tài khoản mở cùng lúc được; **một profile chỉ một session** — session thứ hai báo
  `Browser is already in use`.
- Tài khoản mới hoặc profile hết session: trang login kẹt Cloudflare ở headless → mở lại `--headed`,
  để anh đăng nhập tay, rồi `close`. Thêm một dòng vào bảng trong `vault/profiles/README.md`.
- Cần cùng một tài khoản ở nhiều session song song, hoặc chạy E2E: `state-save` từ session profile
  ra `vault/auth-<tk>.json` **ngay trước khi dùng**, rồi mở session thường và `state-load` file đó.
- Session thường (không `--profile`) vẫn tự nạp `vault/auth.json` qua `cli.config.json`. Profile
  **không** nạp file này (đo: profile mới có 0 cookie).
- Không dùng `--persistent`: cũng là profile nhưng thư mục nằm trong
  `~/Library/Caches/ms-playwright/daemon/…`, dễ bị dọn và khó tìm.
- MyOwnBrain: 14/11/2026 — **đừng mở profile này bằng Chrome thường** (`open -na "Google Chrome"
  --user-data-dir=…`) khi thiếu `--use-mock-keychain --password-store=basic` ngay từ lần mở đầu:
  Chrome xoá hết cookie không giải mã được, mất cả phiên Shopify lẫn Google của profile.

**Hai loại mật khẩu, đừng gộp làm một.**

Vault **không có** email/mật khẩu đăng nhập **Admin** — gặp trang login Admin thì để user đăng
nhập tay trong session profile của tài khoản đó.

Vault **có** mật khẩu **Password protection của storefront**, key `<nhóm>.storefront_password`
(nhóm nào ứng với store nào: skill `brain-secrets`). Gặp cổng này thì tự lấy và tự điền, không
bắt user làm tay:

    PW=$(get-secret shopify_booking.storefront_password) || exit 1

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
  Cần đăng nhập admin thì dùng `storageState` trong vault — xuất từ profile của tài khoản ngay
  trước khi chạy (§Phiên đăng nhập) — đừng viết bước login vào test.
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
