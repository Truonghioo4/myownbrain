# vault-sample — khuôn dựng lại `vault/`

`vault/` bị `.gitignore` chặn cả thư mục nên **không đi theo clone**. Thư mục này là bản mẫu
**có trong git**: đủ script, đủ tên nhóm và tên key, **không có một giá trị token nào**.

> **Không bao giờ điền token vào file trong `vault-sample/`.** Nó nằm trong git — `.gitignore`
> chặn theo tên file, không đọc nội dung. Token chỉ sống trong `vault/secrets.json`.

## Dựng vault trên máy mới

Cần `jq` (`brew install jq`) — thiếu nó `get-secret` hỏng ở mọi key.

```bash
cd ~/Workspaces/MyOwnBrain
if [ -e vault ]; then echo "vault/ đã có — dừng, không ghi đè"; else
  mkdir -m 700 vault
  cp vault-sample/get-secret vault/
  cp vault-sample/secrets.example.json vault/secrets.json
  chmod 700 vault/get-secret
  chmod 600 vault/secrets.json
fi
mkdir -p ~/.local/bin && ln -sfn ~/Workspaces/MyOwnBrain/vault/get-secret ~/.local/bin/get-secret
get-secret --list    # toàn dấu "·" = chưa điền key nào, đúng như mong đợi
```

Có `secrets.json` từ máy cũ thì chép nó vào `vault/` qua kênh an toàn (**không** qua git, chat,
email) thay cho dòng `cp vault-sample/secrets.example.json`.

Điền token: sửa tay `vault/secrets.json`, cách lấy từng key nằm ở `_hint` của nhóm đó. Sửa xong
kiểm JSON — file vỡ làm `get-secret` trả exit 2 cho **mọi** key:

```bash
jq -e . vault/secrets.json >/dev/null && echo ok
```

Key để trống thì `get-secret` trả exit 1 → skill báo `[BLOCKED]`. Đó là hành vi đúng, không
phải hỏng.

## File

| File mẫu | Thành gì trong `vault/` |
|---|---|
| `get-secret` | Y hệt. Script đọc key: `get-secret <nhóm.key>`, `get-secret --list`. Exit `0` có giá trị · `1` trống · `2` file hỏng/không thấy |
| `secrets.example.json` | Đổi tên thành `secrets.json`. Đủ nhóm/key, giá trị rỗng; chỉ giữ cấu hình chung (host, api_base, api_version) |
| *(không có mẫu)* `auth.json`, `auth-*.json` | Phiên đăng nhập Playwright (storageState), tự sinh bằng `playwright-cli state-save` — xem `.claude/skills/brain-playwright/references/auth-state.md`. Cố ý không có file rỗng: `install.sh` dựa vào việc `vault/auth.json` vắng mặt để nhắc đăng nhập |

## Giữ mẫu khớp với vault thật

Thêm key vào `vault/secrets.json` thì thêm cùng key vào `secrets.example.json` với giá trị `""`.
Kiểm lệch (chỉ so **tên key**, không in giá trị):

```bash
keys() { jq -r 'paths(scalars) | map(tostring) | select(any(startswith("_")) | not) | join(".")' "$1" | sort; }
diff <(keys vault/secrets.json) <(keys vault-sample/secrets.example.json) && echo "khớp"
```

Kiểm mẫu không lọt token (mọi giá trị ngoài `_*` và cấu hình chung phải rỗng):

```bash
jq -r 'paths(scalars) as $p | select(($p|map(tostring)|any(startswith("_"))) | not)
       | select(getpath($p) != "") | $p | join(".")' vault-sample/secrets.example.json
```

Dòng in ra chỉ được là các key cấu hình chung ở bảng trên.

Luật dùng secret (không in giá trị, không truyền qua tham số dòng lệnh, thiếu key thì
`[BLOCKED]`): skill `secrets` — `.claude/skills/brain-secrets/SKILL.md`.
