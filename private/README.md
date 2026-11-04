# private/ — API keys, credentials, secrets

> **MyOwnBrain:** nguồn thật là `vault/`, lấy bằng `get-secret <key>` (skill `secrets`).
> `private/keys.json` là **bản sinh ra** từ vault cho tool theo chuẩn, chỉ gồm key của chủ brain —
> xoay token ở vault rồi chạy `zsh tools/sync-private-keys.sh`, đừng sửa tay.
> `private/ag_keys.json` của `constitutional-gate` chưa tạo: vault không có key OpenAI.

This folder holds **all secrets you need locally**: API tokens, service-account JSON, OAuth credentials, anything sensitive.

## Rules

1. `private/` is **gitignored**. Never commit anything from this folder.
2. Never paste contents of `private/` into chat, Slack, or pull requests.
3. If you suspect a key leaked, rotate it immediately and notify the owner of the service.
4. One file per service when sensible. JSON is preferred for structured creds.
5. Reference files from your tools via env or relative path — never hardcode absolute paths.

## Standard naming

| File | Purpose |
|---|---|
| `keys.json` | All-in-one key bag (loose API keys) |
| `sa-<service>.json` | Google service account for `<service>` |
| `<vendor>-oauth.json` | OAuth tokens / refresh tokens |

## Example

See `keys.example.json` in this folder. Copy it to `keys.json` and fill in your real values:

```bash
cp private/keys.example.json private/keys.json
# then edit private/keys.json
```

## Loading creds in scripts

```ts
// tools/example-with-creds.ts
import keys from "../private/keys.json";

const token = keys.pipedrive.api_token;
// use it...
```

Or via env in `.env`:

```
PIPEDRIVE_API_TOKEN=...
```

## Rotation policy

- Rotate any token shared with another person when they leave the team.
- Rotate yearly even if no incident.
- Track rotation date in `keys.json` under each entry's `last_rotated`.
