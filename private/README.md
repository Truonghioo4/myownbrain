# private/ — kho secret của brain

Một kho duy nhất: `private/keys.json`, đọc bằng `get-keys <nhóm.key>`. Luật dùng (không in giá trị, không
truyền qua tham số dòng lệnh, thiếu key thì `[BLOCKED]`): skill `brain-secrets`.

> **Không bao giờ điền token vào file được track.** `.gitignore` chặn theo tên file, không đọc nội dung, và
> brain là repo GitHub public.

## File

`.gitignore` chặn cả thư mục (`private/*`), chỉ mở cho ba file không chứa giá trị nào.

| File | Trong git? | Là gì |
|---|---|---|
| `README.md` | có | File này |
| `get-keys` | có | Script đọc key. `get-keys <nhóm.key>` in giá trị; `get-keys --list` liệt kê key đã điền (không in giá trị). Exit `0` có giá trị · `1` trống hoặc không có · `2` file hỏng hoặc không thấy |
| `keys.example.json` | có | Khuôn: đủ nhóm và key, giá trị rỗng; chỉ giữ cấu hình chung (host, api_base, api_version) |
| `keys.json` | **không** | Kho thật, quyền `600` |
| `auth-<tk>.json` | **không** | File tạm khi test đa luồng: storageState xuất từ profile ngay trước khi chạy, xoá khi xong (`.agents/skills/brain-playwright/SKILL.md` §Phiên đăng nhập) |

## Dựng trên máy mới

`install.sh` đã link sẵn `~/.local/bin/get-keys`. Còn lại là tạo `keys.json` (cần `jq`; `~/.local/bin` phải
nằm trong `PATH`):

```bash
cd ~/Workspaces/MyOwnBrain
chmod 700 private
if [ -e private/keys.json ]; then echo "keys.json đã có — dừng, không ghi đè"; else
  cp private/keys.example.json private/keys.json && chmod 600 private/keys.json
fi
get-keys --list    # toàn dấu "·" = chưa điền key nào, đúng như mong đợi
```

Có `keys.json` từ máy cũ thì chép qua kênh an toàn (**không** qua git, chat, email) thay cho dòng `cp`.

### Máy còn `vault/` kiểu cũ (trước 18/12/2026)

```bash
cd ~/Workspaces/MyOwnBrain
rm -f private/keys.json                       # bản sinh cũ, trùng token với vault
mv vault/secrets.json private/keys.json && chmod 600 private/keys.json
mkdir -p .playwright && mv vault/profiles .playwright/profiles
zsh install.sh                                # link get-keys, thay config playwright
```

Sau đó soát `vault/` còn gì (các `auth*.json` không dùng nữa) rồi mới xoá thư mục đó.

## Sửa key

Sửa tay `private/keys.json`; cách lấy từng key nằm ở `_hint` của nhóm. Sửa xong kiểm JSON — file vỡ làm
`get-keys` trả exit `2` cho **mọi** key:

```bash
jq -e . private/keys.json >/dev/null && echo ok
```

Thêm key thì thêm cùng key vào `keys.example.json` với giá trị `""`. Kiểm hai file khớp tên key:

```bash
keys() { jq -r 'paths(scalars) | map(tostring) | select(any(startswith("_")) | not) | join(".")' "$1" | sort; }
diff <(keys private/keys.json) <(keys private/keys.example.json) && echo "khớp"
```

Kiểm khuôn không lọt token (dòng in ra chỉ được là key cấu hình chung):

```bash
jq -r 'paths(scalars) as $p | select(($p|map(tostring)|any(startswith("_"))) | not)
       | select(getpath($p) != "") | $p | join(".")' private/keys.example.json
```

## Lỡ để lộ

Coi như đã lộ: **revoke ngay**, rồi mới tính xoá khỏi log hay lịch sử git. Xoá file không thu hồi được token
đã ra ngoài.
