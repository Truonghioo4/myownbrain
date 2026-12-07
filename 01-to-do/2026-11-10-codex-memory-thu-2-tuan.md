---
status: cancelled
priority: P2
created: 2026-11-10
due: 2026-11-24
---

# Đọc kho memory gốc của Codex sau 2 tuần thử "chỉ ghi"

## Chuyển hướng 11/11/2026

Anh chọn triển khai sync một chiều từ memory đã duyệt trong brain sang kho native,
thay cho tiếp tục thử tự sinh đến 24/11. Đã bật đọc bản export, tắt input mới và dùng
service giữ native workspace lock để ngăn consolidation cũ ghi đè. Các mục kiểm
thử hai tuần dưới đây giữ làm lịch sử, không tiếp tục chạy theo hạn cũ.

Kết quả, giới hạn và cách rollback ở
[bàn giao CODEX-MEMORY-SYNC](../tickets/MyOwnBrain/CODEX-MEMORY-SYNC/r/handoff.md).

## Why
Ngày 10/11/2026 bật `features.memories` của Codex ở chế độ chỉ ghi, không nạp, để xem Codex tự rút
được gì từ phiên của anh trước khi quyết định có tin nó hay không. Brain vẫn là nguồn duy nhất:
không lọc thì kho này vô ích.

## Done when
- [ ] Đọc `memory_summary.md`, `MEMORY.md`, `rollout_summaries/` trong kho, báo anh Codex rút ra gì
- [ ] Đánh dấu thứ đáng đưa vào brain → `/brain-memory` (có duyệt) hoặc `/brain-lesson`
- [ ] Anh chốt: bật nạp (`use_memories = true`), giữ chỉ ghi, hay tắt hẳn
- [x] (07/12: đã gỡ hẳn hook này ở cả Claude lẫn Codex) Cùng lúc chốt `brain-session-capture` trong `.codex/hooks.json`: giữ memory Codex thì hook này
  thừa với phiên Codex (không ai đọc `knowledge/inbox/`, đo 11/11); tắt memory Codex thì giữ làm nguồn
  cho bước chưng cất

## Context
- `CODEX_HOME` thật (Orca): `~/Library/Application Support/orca/codex-accounts/d8e34340-aedc-42c6-b615-2fe5988eea20/home`
- Kho: `$CODEX_HOME/memories_v2/` (profile mới mặc định v2); xem cả `$CODEX_HOME/memories/` phòng khi ra v1
- Config sửa ở **`~/.codex/config.toml`** (bản gốc), không phải ở `$CODEX_HOME`: Orca
  (`codexConfigSync`) chép đè bản gốc sang home tài khoản mỗi lần mở phiên Codex hay lấy rate limit, nên
  sửa thẳng ở `$CODEX_HOME` bị mất (đo 10/11: mất trong vài phút). Đã thêm `[features] memories = true`,
  `[memories] generate_memories = true`, `use_memories = false`. Bản lưu trước khi sửa:
  `~/.codex/config.toml.bak-memories-20261110`. Tắt: xoá hai khối đó.
- Codex chạy ngoài Orca (dùng `~/.codex`) cũng bật theo, kho ở `~/.codex/memories_v2/`
- Đã kiểm 10/11 18:12: mở một tab Codex qua `orca agent launch` thì Orca chép sang, giữ cả
  `[features] memories` lẫn `[memories]`; `codex features list` ở home tài khoản ra `true`
- Codex chỉ rút phiên đã nghỉ ≥ 6 tiếng, tối đa 2 phiên mỗi lần mở, phiên không quá 10 ngày
- Không symlink vào kho: phase 2 xoá mọi symlink, tool memory từ chối symlink (Codex 0.167.0)

## Notes
- `use_memories = false` tắt nạp theo code tag `rust-v0.167.0`, `ext/memories/src/extension.rs:48`
  (`enabled = Feature::MemoryTool && use_memories`). Chưa đo được lúc chạy: `codex debug prompt-input`
  không render phần memory kể cả khi `use_memories = true`.
