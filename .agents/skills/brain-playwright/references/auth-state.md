# Phiên đăng nhập và config của playwright-cli

MyOwnBrain: 18/12/2026 bỏ `auth.json`. Đăng nhập chỉ đi qua profile; file state chỉ xuất tạm cho test đa
luồng (`SKILL.md` §Phiên đăng nhập).

| File | Vai trò |
|---|---|
| `$BRAIN_ROOT/.playwright/cli.config.json` | **Bản gốc duy nhất.** CLI đọc nó qua symlink toàn cục, và đọc thêm lần nữa như config project khi cwd là brain (y hệt nên vô hại). Chỉ khai thứ khác mặc định: `browserName: chromium` + `channel: 'chrome-for-testing'` (mặc định là `chrome` hệ thống), `userAgent` Chrome thường, viewport 1440×900, timeout 90s/15s. **`browserName` bắt buộc đi kèm `channel`**: `mergeConfig` của CLI xoá `channel` khi `browserName` khác `chromium`, kể cả khi bỏ trống → rơi về Chrome hệ thống (đo 18/12/2026, 0.1.27). `headless: true` và cờ `--disable-blink-features=AutomationControlled` là mặc định của CLI nên không khai. **Không có `storageState`**: session thường mở ra sạch. Được track trong git, không chứa đường dẫn hay secret |
| `~/.playwright/cli.config.json` | **Symlink** tới file trên. `install.sh` tạo, máy có file riêng thì thay luôn (không sao lưu), rồi `playwright-cli install-browser chromium`. Sửa config thì sửa file trong brain |
| `$BRAIN_ROOT/.playwright/profiles/<tk>/` | Nguồn đăng nhập duy nhất: profile Chrome theo tài khoản, tự lưu cookie. Bảng tài khoản ở `README.md` cùng thư mục. Thư mục profile bị `.gitignore` chặn |
| `$BRAIN_ROOT/private/auth-<tk>.json` | **Tạm**, chỉ cho test đa luồng: `state-save` từ profile ngay trước khi chạy, xoá khi xong. Path tuyệt đối, nằm trong `private/` (gitignore) |
| `~/.playwright/out/` | snapshot, trace, video, `storage-state-*.json` mặc định |

Secret (email, mật khẩu, token) **chỉ lấy qua `get-keys`**, xem skill `brain-secrets`. Không có
`~/.playwright/secrets.env`, và `PLAYWRIGHT_MCP_SECRETS_FILE` **không** được export — cơ chế
`redactSecrets` của CLI hiện không dùng. Thấy tài liệu cũ nhắc tới nó là tài liệu cũ.

**Chạy nền là mặc định: Chromium không bật cửa sổ.** Đo ngày 10/11/2026: ảnh chụp headless giống hệt
bản có cửa sổ, 0 điểm ảnh khác ở 1440×900. Trang admin kẹt Cloudflare, hoặc cần anh đăng nhập tay, thì
chỉ lần chạy đó thêm `--headed`; thứ tự thử ở `SKILL.md` §Ngoại lệ headless. Đừng đổi config đang dùng
về `headless: false` để né một lần chạy.

Gặp trang login — **hai loại khác nhau, kho key đối xử khác nhau**:

| Trang | `keys.json` có? | Làm gì |
|---|---|---|
| Đăng nhập tài khoản (Shopify Admin, Google…: email + mật khẩu) | **Không** | Mở session profile của tài khoản đó với `--headed`, để anh đăng nhập tay, chờ xác nhận rồi `close` — profile tự lưu |
| Storefront Password protection | **Có** — `<nhóm>.storefront_password` | `get-keys` rồi tự điền: click *"Enter using password"* → fill ô *Password* → *Submit* |

Nhóm nào ứng với store nào: skill `brain-secrets`.

Cổng storefront có **hai giao diện tuỳ đường đi tới** — `snapshot` rồi mới chọn locator:

| Tới bằng cách nào | Locator |
|---|---|
| `/` không cookie → redirect `/password` | ô *"Enter store password"* + nút *Enter* (hiện sẵn) |
| Thẳng `/password` khi đang có cookie | nút *"Enter using password"* ở footer → dialog *Enter password* + nút *Submit* |

**Muốn trạng thái sạch để thử cổng:** mở session thường (không `--profile`) — config không còn
`storageState` nên nó sạch sẵn. `delete-data` không dùng được cho session isolated ("No user data found").

⚠ **File state KHÔNG tự ghi lại, profile thì có.** MyOwnBrain: đo 13/11/2026 — session Shopify Admin không
còn ở `koa.sid`; request vào admin chỉ mang `_merchant_analytics` + `_merchant_essential`, và
`_merchant_essential` **đổi giá trị, đẩy lùi hạn sau mỗi lần dùng**. File state vì thế cũ đi ngay sau
phiên kế tiếp; `auth.json` (30/10) và `auth-mlem-aeag4aat.json` (02/11) đều đã chết khi thử lại ngày
13/11. Hạn ghi trên cookie (~400 ngày) không nói session còn sống. Vì vậy file state chỉ xuất ngay trước
lần chạy đa luồng và xoá khi xong.

## Bẫy

| Bẫy | Hệ quả | Cách tránh |
|---|---|---|
| `state-save` không truyền path | Ghi `~/.playwright/out/storage-state-<timestamp>.json`, sót lại cookie ngoài `private/` | Luôn truyền `$BRAIN_ROOT/private/auth-<tk>.json` |
| `state-save auth.json` (path tương đối) | Ghi ra cwd, thường là repo app, cookie lộ vào git | Path tuyệt đối |
| Quên xoá file state sau khi chạy | Cookie nằm lại trên đĩa, lần sau dùng nhầm file đã chết | `rm -f` ngay khi đóng các session |
| Đường dẫn tương đối trong config | Resolve theo **cwd**, không theo file config — trỏ sai chỗ mà **không báo lỗi gì** | Tuyệt đối |
| Config ở `.playwright/` của repo | Merge đè lên global khi chạy từ repo đó | Brain cố ý giữ bản giống hệt bản toàn cục; repo khác thì đừng tạo, dùng `--config` khi thật sự cần |
| Tưởng `saveSession: true` lưu storage state | Nó bật `SessionLog` (nhật ký thao tác), không đụng gì tới storage state | Chỉ `state-save` mới lưu |
| `config-print` đem đi `jq` | In kèm markdown, không phải JSON thuần | Lọc `sed -n '/^{/,/^}/p'` trước |

Profile (`--profile`) không nhận `storageState` từ config: profile mới mở ra có 0 cookie. Một profile chỉ
mở được ở **một** session (`Browser is already in use … use --isolated`) → cùng tài khoản mà cần song song
thì xuất file state từ profile rồi chạy các session thường, mỗi session `state-load` file đó.
Session gắn với cwd (hash thư mục): `-s=<tên>` mở ở repo A không thấy được từ repo B.
