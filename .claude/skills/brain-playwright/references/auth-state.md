# Auth state cho Shopify Admin / storefront

Mọi thứ nằm **global**, chạy từ bất kỳ cwd nào:

| File | Vai trò |
|---|---|
| `~/.playwright/cli.config.json` | CLI tự đọc (sau default, trước config project/env/flag). Chromium `channel: 'chrome-for-testing'` (Chrome for Testing) kèm cờ `--disable-blink-features=AutomationControlled`, `headless: true`, `storageState` đường dẫn **tuyệt đối**. `install.sh` của brain tạo từ `.claude/skills/brain-playwright/cli.config.json` nếu file chưa có — **không ghi đè** file đang dùng |
| `$BRAIN_ROOT/vault/profiles/<tk>/` | **nguồn chính từ 13/11/2026**: profile Chrome của từng tài khoản Shopify, tự lưu cookie. Mở bằng `-s=<tk> open --profile=…`. Bảng tài khoản → store ở `README.md` cùng thư mục |
| `$BRAIN_ROOT/vault/auth.json` | cho session thường (isolated) và vai chạy song song. **Bắt buộc phải tồn tại**: thiếu file thì mọi session thường báo `Error reading storage state` và không mở được. Từ 13/11/2026 xuất từ profile `truongnd1` (store truong-store-2) — chết thì làm mới: `-s=truongnd1 open --profile=…/truongnd1` → vào admin → `state-save $BRAIN_ROOT/vault/auth.json` → `close`. Nằm trong vault → `chmod 600`, bị `.gitignore` chặn, **không đi theo clone** |
| `~/.playwright/out/` | snapshot, trace, video, `storage-state-*.json` mặc định |

Secret (email, mật khẩu, token) **chỉ lấy qua `get-secret`**, xem skill `brain-secrets`. Không có
`~/.playwright/secrets.env`, và `PLAYWRIGHT_MCP_SECRETS_FILE` **không** được export — cơ chế
`redactSecrets` của CLI hiện không dùng. Thấy tài liệu cũ nhắc tới nó là tài liệu cũ.

**Chạy nền là mặc định: Chromium không bật cửa sổ.** Đo ngày 10/11/2026: ảnh chụp headless giống hệt
bản có cửa sổ, 0 điểm ảnh khác ở 1440×900. Trang admin kẹt Cloudflare thì chỉ lần chạy đó thêm
`--headed`; thứ tự thử ở `SKILL.md` §Ngoại lệ headless. CLI không có cờ ép chạy nền, nên đừng đổi
config đang dùng về `headless: false` để né một lần chạy.

Gặp trang login — **hai loại khác nhau, vault đối xử khác nhau**:

| Trang | Vault có? | Làm gì |
|---|---|---|
| Shopify Admin (email + mật khẩu) | **Không** | Mở session profile của tài khoản đó với `--headed`, để user đăng nhập tay, chờ xác nhận rồi `close` — profile tự lưu |
| Storefront Password protection | **Có** — `<nhóm>.storefront_password` | `get-secret` rồi tự điền: click *"Enter using password"* → fill ô *Password* → *Submit* |

Nhóm nào ứng với store nào: skill `brain-secrets`.

Cổng storefront có **hai giao diện tuỳ đường đi tới** — `snapshot` rồi mới chọn locator:

| Tới bằng cách nào | Locator |
|---|---|
| `/` không cookie → redirect `/password` | ô *"Enter store password"* + nút *Enter* (hiện sẵn) |
| Thẳng `/password` khi đang có cookie | nút *"Enter using password"* ở footer → dialog *Enter password* + nút *Submit* |

**Muốn dựng lại trạng thái sạch để thử cổng:** đừng xoá `vault/auth.json` — nó giữ luôn cookie
Admin mà vault không có credential để đăng nhập lại. `delete-data` cũng không dùng được cho
session isolated ("No user data found"). Cách đúng: `open --config <file>` trỏ `storageState` vào
một state **rỗng tường minh** (`{"cookies":[],"origins":[]}`). Config xếp chồng nên bỏ trống
`storageState` không gỡ được cái global — phải ghi đè bằng giá trị, không bằng sự vắng mặt.
`--config` chỉ nhận ở `open`; lệnh sau đó bám theo `-s=<tên>`.

```bash
playwright-cli -s=auth open <url>
playwright-cli -s=auth state-save "$BRAIN_ROOT/vault/auth.json"
jq -e . "$BRAIN_ROOT/vault/auth.json" >/dev/null   # phải valid JSON
playwright-cli -s=auth close
```

Mọi session sau thừa hưởng state qua `contextOptions.storageState`.

⚠ **`storageState` KHÔNG tự ghi lại.** MyOwnBrain: đo 13/11/2026 — session admin không còn ở
`koa.sid`; request vào admin chỉ mang `_merchant_analytics` + `_merchant_essential`, và
`_merchant_essential` **đổi giá trị, đẩy lùi hạn sau mỗi lần dùng**. File state vì thế cũ đi ngay
sau phiên kế tiếp; `auth.json` (30/10) và `auth-mlem-aeag4aat.json` (02/11) đều đã chết khi thử
lại ngày 13/11. Hạn ghi trên cookie (~400 ngày) không nói session còn sống. Profile tự giữ bản mới
nhất — đó là lý do chuyển sang profile.

## Bẫy

| Bẫy | Hệ quả | Cách tránh |
|---|---|---|
| `state-save` không truyền path | Ghi `~/.playwright/out/storage-state-<timestamp>.json`, không phải chỗ config đọc | Luôn truyền `$BRAIN_ROOT/vault/auth.json` |
| `state-save auth.json` (path tương đối) | Ghi ra cwd, thường là repo app, cookie lộ vào git | Path tuyệt đối |
| Đường dẫn tương đối trong config | Resolve theo **cwd**, không theo file config: ghi `./vault/...` rồi chạy ở `/tmp` là trỏ vào `/tmp/vault` — mất phiên, **không báo lỗi gì** | Tuyệt đối, nên config để ở `~/.playwright/` chứ không trong repo |
| Repo có `.playwright/cli.config.json` riêng | Nó merge đè lên global; `storageState` tương đối trong đó resolve theo cwd | Không tạo config per-repo, dùng `--config` khi thật sự cần |
| Tưởng `saveSession: true` lưu storage state | Nó bật `SessionLog` (nhật ký thao tác), không đụng gì tới storage state | Chỉ `state-save` mới lưu |
| `config-print` đem đi `jq` | In kèm markdown, không phải JSON thuần | Lọc `sed -n '/^{/,/^}/p'` trước |

`contextOptions.storageState` chỉ là đường dẫn **đọc vào** lúc tạo context, không chi phối chỗ ghi ra.

Profile (`--profile`) không nhận `storageState` từ config: profile mới mở ra có 0 cookie. Muốn dựng
profile từ một file state còn sống thì `state-load` một lần, sau đó profile tự giữ. Một profile chỉ
mở được ở **một** session (`Browser is already in use … use --isolated`) → cùng tài khoản mà cần
song song thì xuất file state từ profile rồi chạy các session isolated.
Session gắn với cwd (hash thư mục): `-s=auth` mở ở repo A không thấy được từ repo B.
