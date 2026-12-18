# private/ — kho secret của brain

> **MyOwnBrain:** 18/12/2026 gộp `vault/` cũ vào đây. Một kho duy nhất: `private/keys.json`, đọc bằng
> `get-keys <nhóm.key>`. Luật dùng (không in giá trị, không truyền qua tham số dòng lệnh, thiếu key thì
> `[BLOCKED]`): skill `brain-secrets`.

`.gitignore` chặn cả thư mục (`private/*`), chỉ track ba file **không chứa giá trị nào**:

| File | Trong git? | Là gì |
|---|---|---|
| `README.md` | có | File này |
| `get-keys` | có | Script đọc key: `get-keys <nhóm.key>`, `get-keys --list`. Exit `0` có giá trị · `1` trống · `2` file hỏng/không thấy |
| `keys.example.json` | có | Khuôn: đủ nhóm/key, giá trị rỗng; chỉ giữ cấu hình chung (host, api_base, api_version) |
| `keys.json` | **không** | Kho thật, quyền `600` |
| `auth-<tk>.json` | **không** | Tạm, chỉ khi test đa luồng: storageState xuất từ profile ngay trước khi chạy, xoá khi xong — `.claude/skills/brain-playwright/references/auth-state.md` |

> **Không bao giờ điền token vào file được track.** `.gitignore` chặn theo tên file, không đọc nội dung;
> brain là repo GitHub public.

## Dựng trên máy mới

Cần `jq` (`brew install jq`) — thiếu nó `get-keys` hỏng ở mọi key.

```bash
cd ~/Workspaces/MyOwnBrain
chmod 700 private
if [ -e private/keys.json ]; then echo "keys.json đã có — dừng, không ghi đè"; else
  cp private/keys.example.json private/keys.json && chmod 600 private/keys.json
fi
mkdir -p ~/.local/bin && ln -sfn ~/Workspaces/MyOwnBrain/private/get-keys ~/.local/bin/get-keys
get-keys --list    # toàn dấu "·" = chưa điền key nào, đúng như mong đợi
```

Có `keys.json` từ máy cũ thì chép qua kênh an toàn (**không** qua git, chat, email) thay cho dòng `cp`.

**Máy còn `vault/` cũ** (trước 18/12/2026): `mv vault/secrets.json private/keys.json`, bỏ `auth*.json` (không dùng nữa)
và chuyển `profiles/` sang `.playwright/profiles/`, xoá `private/keys.json` bản sinh cũ trước khi chuyển, chạy lại lệnh `ln` ở trên,
xoá `storageState` khỏi `~/.playwright/cli.config.json`.

## Sửa key

Sửa tay `private/keys.json`, cách lấy từng key nằm ở `_hint` của nhóm. Sửa xong kiểm JSON — file vỡ làm
`get-keys` trả exit 2 cho **mọi** key:

```bash
jq -e . private/keys.json >/dev/null && echo ok
```

Thêm key thì thêm cùng key vào `keys.example.json` với giá trị `""`. Kiểm lệch (chỉ so **tên key**):

```bash
keys() { jq -r 'paths(scalars) | map(tostring) | select(any(startswith("_")) | not) | join(".")' "$1" | sort; }
diff <(keys private/keys.json) <(keys private/keys.example.json) && echo "khớp"
```

Kiểm khuôn không lọt token (dòng in ra chỉ được là key cấu hình chung):

```bash
jq -r 'paths(scalars) as $p | select(($p|map(tostring)|any(startswith("_"))) | not)
       | select(getpath($p) != "") | $p | join(".")' private/keys.example.json
```
