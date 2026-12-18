---
name: brain-secrets
description: Lấy token/credential (API key, password, service account) qua get-keys khi việc khác cần — vị trí kho (`private/keys.json`), mã thoát, luật xử lý, key nào là của ai. Use when the user asks for a token, API key, or credential, or another task is blocked without one.
---

# Kho secret

Kho là `${CLAUDE_PROJECT_DIR}/private/keys.json`, ở Codex là `$BRAIN_ROOT/private/keys.json` — **trong
thư mục brain nhưng không thuộc git repo**. MyOwnBrain: 18/12/2026 gộp `vault/` vào `private/`.
`.gitignore` chặn cả thư mục (`private/*`), chặn theo *thư mục* chứ không theo tên file: từng có
`playwright-shopify-state.json` không khớp pattern tên nào cả. Chỉ `README.md`, `keys.example.json`
(khuôn, giá trị rỗng) và `get-keys` được track.

Hai hệ quả phải nhớ:

1. **Nội dung commit được của brain vẫn không chứa giá trị token nào** — brain chỉ ghi *cách lấy*.
   Dán token vào một file `.md` bất kỳ ngoài `private/` là đẩy nó lên GitHub (MyOwnBrain: 14/12/2026 remote chuyển sang GitHub.), vì `.gitignore` chặn
   được tên file chứ không đọc được nội dung file.
2. **Clone brain ở máy khác sẽ KHÔNG có `keys.json`.** Máy mới thấy `get-keys` trả rỗng thì đó là
   kho chưa dựng, không phải mất token. Dựng: `private/README.md`.

## Lấy key

`get-keys` đã có trong PATH, gọi trần được từ bất kỳ đâu — nó tự dò `keys.json` theo
vị trí thật của chính nó, chịu được symlink và đổi tên thư mục.

    get-keys --list                        # key nào đã điền — KHÔNG in giá trị
    get-keys slack.personal_access_token   # đọc một key

**Mã thoát** — bắt cho đúng, đừng chạy tiếp với chuỗi rỗng:

| Mã | Nghĩa | Làm gì |
|---|---|---|
| `0` | có giá trị | dùng |
| `1` | chưa điền / key không tồn tại | trả `[BLOCKED] chưa cấu hình <key>` rồi **dừng** |
| `2` | file hỏng hoặc không thấy `keys.json` | JSON vỡ → **mọi** key cùng lỗi. Đừng tưởng mất token |

Mẫu dùng đúng:

    TOKEN=$(get-keys vercel.token) || { echo "[BLOCKED] chưa cấu hình vercel.token"; exit 1; }

## Bốn luật

1. **Token chỉ sống trong `private/keys.json`.** Không copy sang skill, memory, log, comment, hay git;
   đừng thêm bản chép nào khác.
2. **Không in giá trị ra output.** Kể cả khi debug — dùng `--list` để biết key có hay không,
   không cần thấy giá trị.
3. **Không truyền qua tham số dòng lệnh** — lộ trong `ps`. Đọc vào biến rồi dùng qua header,
   stdin, hoặc file config `600` xoá ngay sau khi dùng.
4. **Thiếu key thì trả `[BLOCKED]`, không tự đi tìm chỗ khác.** Không giải mã từ
   `appServiceAccounts`, không moi từ `.env` của repo, không hỏi xin qua kênh chat.

## Verify một token vừa điền

Điền xong **phải thử**, đừng tin vào việc "đã dán đúng". Token đi qua file config của curl để
không lộ trong `ps` (`printf` là builtin nên không sinh tiến trình):

    umask 077
    TOKEN=$(get-keys shopify_booking.admin_api_token) || exit 1
    DOMAIN=$(get-keys shopify_booking.store_domain)
    CFG=$(mktemp); { printf 'header = "X-Shopify-Access-Token: %s"\n' "$TOKEN"; } > "$CFG"
    curl -K "$CFG" -s "https://$DOMAIN/admin/api/2025-10/shop.json"      | jq .shop.myshopify_domain
    curl -K "$CFG" -s "https://$DOMAIN/admin/oauth/access_scopes.json"   | jq '.access_scopes|length'
    rm -f "$CFG"; unset TOKEN

`access_scopes` nằm ở `/admin/oauth/`, **không** dưới `/admin/api/<version>/` — gọi sai chỗ trả
`null` chứ không báo lỗi, rất dễ đọc nhầm thành "token không có scope nào".

Số scope trả về phải **khớp dòng `scopes` trong `.toml`** của app. Lệch nghĩa là token thuộc app
khác, hoặc app đã đổi scope mà chưa cài lại.

**Bắt buộc chạy đối chứng âm.** Một lần gọi trả HTTP 200 **không chứng minh token đúng** — có
thể công cụ đang dùng phiên đăng nhập sẵn và bỏ qua token bạn truyền vào. Chạy lại đúng lệnh đó
với token cố tình sai; chỉ khi nó **fail** (401, hoặc CLI báo *"custom token provided can't be
used"*) thì kết quả thành công kia mới có nghĩa.

## Sửa hoặc thêm key

Không có script ghi — sửa tay `${CLAUDE_PROJECT_DIR}/private/keys.json`. Hai thứ phải tự nhớ:

1. **Giữ quyền `600`.** Lỡ đổi thì `chmod 600 private/keys.json`.
2. **Kiểm JSON trước khi đóng**: `jq -e . private/keys.json >/dev/null && echo ok`.
   File vỡ làm `get-keys` trả exit 2 cho *mọi* key — rất dễ tưởng nhầm là mất token.

## Nếu lỡ để lộ
Coi như đã lộ, **revoke ngay** rồi mới tính chuyện xoá khỏi log hay lịch sử git.
Xoá file không thu hồi được token đã ra ngoài; chỉ revoke mới thu hồi.
