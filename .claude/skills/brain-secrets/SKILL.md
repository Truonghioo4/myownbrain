---
name: brain-secrets
description: Lấy token/credential (API key, password, service account) qua get-secret khi việc khác cần — vị trí vault, mã thoát, luật xử lý, key nào là của ai. Use when the user asks for a token, API key, or credential, or another task is blocked without one.
---

# Kho secret

Vault nằm ở `${CLAUDE_PROJECT_DIR}/vault/`, ở Codex là `$BRAIN_ROOT/vault/` — **trong thư mục
brain nhưng không thuộc git repo**.
`.gitignore` chặn cả thư mục (`/vault/`), chặn theo *thư mục* chứ không theo tên file: từng có
`playwright-shopify-state.json` không khớp pattern tên nào cả.

Hai hệ quả phải nhớ:

1. **Nội dung commit được của brain vẫn không chứa giá trị token nào** — brain chỉ ghi *cách lấy*.
   Dán token vào một file `.md` bất kỳ ngoài `vault/` là đẩy nó lên GitHub (MyOwnBrain: 14/12/2026 remote chuyển sang GitHub.), vì `.gitignore` chặn
   được tên file chứ không đọc được nội dung file.
2. **Clone brain ở máy khác sẽ KHÔNG có vault** — thứ duy nhất trong thư mục không đi theo repo.
   Máy mới thấy `get-secret` trả rỗng thì đó là vault chưa dựng, không phải mất token.

Đường dẫn `CeloBrain/3-resources/secrets` vẫn dùng được: nó là symlink trỏ về đây, để các script
cũ hardcode đường dẫn đó không gãy. File thật chỉ tồn tại một chỗ.

## Lấy key

`get-secret` đã có trong PATH, gọi trần được từ bất kỳ đâu — nó tự dò vị trí vault theo
vị trí thật của chính nó, chịu được symlink và đổi tên thư mục.

    get-secret --list                        # key nào đã điền — KHÔNG in giá trị
    get-secret slack.personal_access_token   # đọc một key

**Mã thoát** — bắt cho đúng, đừng chạy tiếp với chuỗi rỗng:

| Mã | Nghĩa | Làm gì |
|---|---|---|
| `0` | có giá trị | dùng |
| `1` | chưa điền / key không tồn tại | trả `[BLOCKED] chưa cấu hình <key>` rồi **dừng** |
| `2` | file hỏng hoặc không thấy vault | JSON vỡ → **mọi** key cùng lỗi. Đừng tưởng mất token |

Mẫu dùng đúng:

    TOKEN=$(get-secret vercel.token) || { echo "[BLOCKED] chưa cấu hình vercel.token"; exit 1; }

## Bốn luật

1. **Token chỉ sống trong vault.** Không copy sang skill, memory, log, comment, hay git. Ngoại lệ
   duy nhất, chủ brain chốt 04/11/2026: `private/keys.json` do `tools/sync-private-keys.sh` sinh ra
   (gitignore, quyền 600, chỉ key của chủ brain) — đừng sửa tay, đừng thêm bản chép nào khác.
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
    TOKEN=$(get-secret shopify_booking.admin_api_token) || exit 1
    DOMAIN=$(get-secret shopify_booking.store_domain)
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

Không có script ghi — sửa tay `${CLAUDE_PROJECT_DIR}/vault/secrets.json`. Hai thứ phải tự nhớ:

1. **Giữ quyền `600`.** Lỡ đổi thì `chmod 600 secrets.json`.
2. **Kiểm JSON trước khi đóng**: `jq -e . secrets.json >/dev/null && echo ok`.
   File vỡ làm `get-secret` trả exit 2 cho *mọi* key — rất dễ tưởng nhầm là mất token.

## Nếu lỡ để lộ
Coi như đã lộ, **revoke ngay** rồi mới tính chuyện xoá khỏi log hay lịch sử git.
Xoá file không thu hồi được token đã ra ngoài; chỉ revoke mới thu hồi.
