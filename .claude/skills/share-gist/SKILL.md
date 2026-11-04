---
name: share-gist
description: Share quick code/SQL/snippet ra gist (private default), lưu URL vào inbox/shared/
---

# /share-gist

## Khi nào dùng

- Share quick code snippet, SQL query, log dump cho đồng nghiệp.
- Không muốn paste 100 dòng code vào Slack/email.

## Quy trình

1. Hỏi:
   - Paste code HOẶC file path
   - Language (auto-detect từ extension nếu file)
   - Description (1 dòng — gist này về gì)
   - Visibility: **private** (default) / public
2. **Security scan (BẮT BUỘC)** — regex check content for:
   - API key patterns: `sk-`, `ghp_`, `xoxb-`, `AIza`, `eyJ` (JWT)
   - `password=`, `token=`, `secret=`, `api_key=`
   - JSON files có `"private_key"`, `"client_secret"`
   - Bearer tokens, basic auth headers
   - **REFUSE** nếu detect, list lý do. User phải sanitize trước.
3. Check `gh` CLI installed: `command -v gh`. Nếu không: in `brew install gh && gh auth login`.
4. Run gist create:
   ```bash
   # Từ file:
   gh gist create <file> --desc "<desc>" [--public]
   # Từ stdin:
   echo "$content" | gh gist create --filename "snippet.<ext>" --desc "<desc>" [--public] -
   ```
5. Capture URL từ output.
6. Lưu URL + context vào `00-inbox/shared/$(date +%Y-%m-%d)-<slug>.md`:
   ```markdown
   ---
   type: shared
   date: YYYY-MM-DD
   url: <gist url>
   language: <lang>
   visibility: private | public
   ---

   # <desc>

   <gist url>

   ## Context

   (1-2 dòng vì sao share, cho ai)
   ```
7. Output: URL + path log file. Copy URL vào clipboard (`pbcopy`).

## Notes

- Default private — user phải explicit `--public` cho public.
- Public gist KHÔNG private repo — gist public là **searchable trên Google**. Double confirm trước public.
- KHÔNG share `private/*.json` SA keys — refuse with strong warning.
- Nếu `00-inbox/shared/` chưa tồn tại: tạo.
- Log file mục đích: 6 tháng sau muốn tìm "gist mình share về X" — search log dễ hơn search GitHub.
- `gh` chưa auth: hướng dẫn `gh auth login`, chọn GitHub.com → HTTPS → web browser.
