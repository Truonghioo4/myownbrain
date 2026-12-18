# Audit Skills

Quét `.claude/skills/` (hoặc bất kỳ thư mục/file nào) tìm lỗi bảo mật: hardcoded keys, tokens, credentials, internal IPs, secrets.

## Usage

```
/audit-skills                          # Scan toàn bộ .claude/skills/
/audit-skills ops-openclaw-audit       # Scan 1 skill cụ thể
/audit-skills /path/to/any/folder      # Scan thư mục bất kỳ
```

## Arguments

- Không có argument: scan `.claude/skills/` trong project hiện tại
- Tên skill: scan `.claude/skills/{tên}/`
- Path tuyệt đối hoặc tương đối: scan thư mục/file đó

## What it checks

1. Hardcoded API keys & tokens (patterns: `sk-`, `Bearer `, `GOCSPX-`, `AIza`, `xoxb-`, `xoxp-`, `ghp_`, `glpat-`, `AKIA`)
2. Passwords & secrets in code (`password:`, `secret:`, `token:`, `api_key:`)
3. Private keys & certificates (PEM, RSA)
4. URLs with auth tokens in query params
5. .env files hoặc credential files trong skill directory
6. Internal IPs & SSH hosts hardcoded
7. Base64-encoded credentials
8. Large files hoặc node_modules bị include nhầm

## Output

Bảng findings theo severity (HIGH / MEDIUM / LOW) với file path, line number, mô tả.

## Rules

- Exclude `node_modules/`, `.git/`, `__pycache__/`, `private/` (kho secret thật — không bao giờ quét hay in ra), `.claude/skills/brain-design/references/sources/`
- Không sửa file — chỉ báo cáo
- Nếu không tìm thấy issue nào: báo PASS

ARGUMENTS: $ARGUMENTS

## Steps

1. Xác định target path:
   - Không có arg → `.claude/skills/` **và** `skills/` (MyOwnBrain: skill `/brain:*` nằm ở `skills/`)
   - Arg là tên skill → `.claude/skills/{arg}/`, không có thì `skills/{arg}/`
   - Arg là path → dùng path đó
2. Scan tất cả files (trừ excluded dirs) bằng grep patterns
3. Phân loại findings theo severity
4. Output report dạng bảng markdown