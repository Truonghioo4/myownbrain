---
name: brain-gws
description: Đọc, tìm, soạn nháp Gmail và thao tác Google Drive, Calendar, Docs, Sheets bằng CLI `gws` cài sẵn trên máy. Gửi mail chỉ khi anh xác nhận rõ — mặc định tạo nháp. Use when the user asks to read, search, or draft email, or to manage Google Drive, Calendar, Docs, or Sheets.
---

# Google Workspace qua `gws`

`gws` cài ở `/opt/homebrew/bin/gws`. Việc Gmail, Drive, Calendar, Docs, Sheets thì dùng nó.

**Gửi mail:** chỉ gửi khi anh đã xác nhận rõ nội dung cuối cùng. Mặc định tạo nháp, hoặc trình
nguyên văn mail trước khi gửi.

## Gmail

```bash
# Mail gần đây · tìm theo truy vấn (q)
gws gmail users messages list --params '{"userId": "me", "maxResults": 10}'
gws gmail users messages list --params '{"userId": "me", "q": "is:unread", "maxResults": 5}'

# Đọc một mail
gws gmail users messages get --params '{"userId": "me", "id": "<MESSAGE_ID>", "format": "full"}'

# Tạo nháp (raw = RFC 822 mã base64url)
gws gmail users drafts create --params '{"userId": "me"}' --json '{"message": {"raw": "<BASE64_URL_ENCODED_RFC822_MESSAGE>"}}'
```

## Tra schema và API

```bash
gws schema gmail.users.messages.list
gws gmail --help
```
