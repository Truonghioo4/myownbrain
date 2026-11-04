# tools/ — script của brain

| File | Dùng làm gì | Ai gọi |
|---|---|---|
| `brain-shell.zsh` | Lệnh `claude-brain` / `codex-brain` | `~/.zshrc` (cài bằng `install.sh`) |
| `brain-sync.sh` | Tự commit + push brain mỗi giờ | LaunchAgent `com.truongnd1.brain-sync` |
| `codex-memory-hook.sh` | Hook SessionStart: nạp rule + mục lục memory cho Codex | `.codex/hooks.json` |
| `memory-format.sh` | Soát khuôn file memory | `brain-sync.sh`, skill `brain-memory` |
| `sync-private-keys.sh` | Sinh `private/keys.json` từ `vault/` | Skill `brain-secrets` |
| `bun-run.sh` | Tìm `bun` rồi chạy script `.ts` | Skill `read-guard`, `harness-retro` |
| `flow-bot-usage.py`, `orca-bots-link.py`, `orca_bot_homes.py` | Đo và nối bot Orca | Skill `orcabots-orchestrator`, `60-guides/orca-bots-local.md` |

Thêm tool mới thì ghi một dòng vào bảng này. Credential đọc từ `private/` hoặc `.env`, không viết thẳng vào script.
