# Config và file state của playwright-cli — bẫy

MyOwnBrain: 18/12/2026 bỏ `auth.json`. Đăng nhập chỉ đi qua profile; file state chỉ xuất tạm cho test đa
luồng (`SKILL.md` §Phiên đăng nhập).

| File | Vai trò |
|---|---|
| `$BRAIN_ROOT/.playwright/cli.config.json` | **Bản gốc duy nhất**, track trong git, không chứa đường dẫn hay secret. CLI đọc nó qua symlink toàn cục, và đọc thêm lần nữa như config project khi cwd là brain (y hệt nên vô hại). Nội dung: `SKILL.md` §Config |
| `~/.playwright/cli.config.json` | **Symlink** tới file trên. `install.sh` tạo, máy có file riêng thì thay luôn (không sao lưu), rồi `playwright-cli install-browser chromium`. Sửa config thì sửa file trong brain |
| `$BRAIN_ROOT/.playwright/profiles/<tk>/` | Nguồn đăng nhập duy nhất: profile Chrome theo tài khoản, tự lưu cookie. Bị `.gitignore` chặn |
| `$BRAIN_ROOT/private/auth-<tk>.json` | **Tạm**, chỉ cho test đa luồng: `state-save` từ profile ngay trước khi chạy, xoá khi xong. Path tuyệt đối, nằm trong `private/` (gitignore) |
| `~/.playwright/out/` | snapshot, trace, video, `storage-state-*.json` mặc định |

Secret chỉ lấy qua `get-keys` (skill `brain-secrets`). Không có `~/.playwright/secrets.env`, và
`PLAYWRIGHT_MCP_SECRETS_FILE` không được export — `redactSecrets` của CLI không dùng. Tài liệu nào nhắc tới nó
là tài liệu cũ.

**Chạy nền không làm khác ảnh chụp.** Đo 10/11/2026: ảnh headless giống hệt bản có cửa sổ, 0 điểm ảnh khác ở
1440×900. Khi nào mới thêm `--headed`: `SKILL.md` §Chạy nền.

**Muốn trạng thái sạch** (thử cổng mật khẩu, luồng khách lần đầu): mở session thường — config không có
`storageState` nên nó sạch sẵn. `delete-data` không dùng được cho session isolated ("No user data found").

## Bẫy

| Bẫy | Hệ quả | Cách tránh |
|---|---|---|
| Bỏ `browserName`, chỉ khai `channel` | `mergeConfig` của CLI xoá `channel` khi `browserName` khác `chromium` → chạy Chrome hệ thống, không báo gì (đo 18/12/2026, CLI 0.1.27) | Luôn khai cặp `browserName: chromium` + `channel` |
| `state-save` không truyền path | Ghi `~/.playwright/out/storage-state-<timestamp>.json`, cookie sót ngoài `private/` | Luôn truyền `$BRAIN_ROOT/private/auth-<tk>.json` |
| `state-save auth.json` (path tương đối) | Ghi ra cwd, thường là repo app → cookie lộ vào git | Path tuyệt đối |
| Quên xoá file state sau khi chạy | Cookie nằm lại trên đĩa, lần sau dùng nhầm file đã chết | `rm -f` ngay khi đóng các session |
| Đường dẫn tương đối trong config | Resolve theo **cwd**, không theo file config — trỏ sai chỗ mà không báo lỗi | Tuyệt đối |
| Repo khác có `.playwright/cli.config.json` | Trộn đè lên config toàn cục khi chạy từ repo đó | Brain cố ý giữ bản y hệt; repo khác thì đừng tạo, dùng `--config` khi thật cần |
| Tưởng `saveSession: true` lưu storage state | Nó bật nhật ký thao tác, không đụng storage state | Chỉ `state-save` mới lưu |
| `config-print` đem đi `jq` | In kèm markdown, không phải JSON thuần | Lọc `sed -n '/^{/,/^}/p'` trước |

**File state không tự ghi lại, profile thì có.** Đo 13/11/2026 trên một trang admin: request chỉ mang hai
cookie phiên, và một trong hai **đổi giá trị, lùi hạn sau mỗi lần dùng**. File state vì thế cũ đi ngay sau phiên
kế tiếp — hai file state chụp ngày 30/10 và 02/11 đều đã chết khi thử lại ngày 13/11, dù hạn ghi trên cookie còn
~400 ngày. Profile tự giữ bản mới nhất.

Profile (`--profile`) không nhận `storageState` từ config: profile mới mở ra có 0 cookie. Muốn dựng profile từ một
file state còn sống thì `state-load` một lần, sau đó profile tự giữ. Một profile chỉ mở được ở **một** session
(`Browser is already in use … use --isolated`). Session gắn với cwd (hash thư mục): `-s=<tên>` mở ở repo A không
thấy được từ repo B.
