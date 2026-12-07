# Gỡ hết hook Claude/Codex của brain

07/12/2026. Anh chốt: "xoá hết hook đi, không cần", rồi "gỡ hết vì brain giờ ít khi dùng để dev, chủ yếu là research".

## Đã gỡ

| Hook | Sự kiện | Làm gì |
|---|---|---|
| `brain-session-capture` | Stop, SessionEnd (Claude + Codex) | Ghi dấu vết phiên vào `knowledge/inbox/`: 4.386 file, không gì đọc |
| `brain-subagent-log` | SubagentStop | Ghi `subagent-stop.jsonl`: 842/924 dòng status `?`, không gì đọc |
| `brain-rules-inject` | PreToolUse Read/Edit/Write | Bơm `.claude/rules/` có `paths:` cho subagent |
| `brain-lessons-inject` | PreToolUse (Claude + Codex) | Nhắc đường dẫn bài học khi khớp `triggers:` |
| `brain-agent-gate` | PreToolUse Agent/Task | Chặn vai gọi vai, chặn `name` cho vai `brain-*`, ghi `agents.jsonl` |
| `brain-pre-commit` | git pre-commit | Chặn commit file tri thức sai khuôn; kéo theo `tools/brain-sync.test.sh` (dùng fixture của nó) |

Kèm theo: bỏ `triggers:` khỏi 55 bài học và khuôn của skill `brain-lesson`; §Cất cánh rút còn hai đường (rule, guard/test).

Dữ liệu cũ (`knowledge/inbox/`, `private/telemetry/`) ở `~/.Trash/brain-hooks-cleanup-20261207/`. Script lấy lại bằng git.

## Đánh đổi

- Subagent không còn tự nhận rule `paths:` khi chạm file: brief subagent phải nêu rule cần đọc (CLAUDE.md §Riêng Claude Code đã dặn).
- Bài học không còn tự nhắc; ai cần thì tra `knowledge/lessons/`.
- File tri thức sai khuôn không bị chặn lúc commit: `brain-sync` vẫn giữ lại file sai khuôn (gọi `format.sh`), `brain-doctor` vẫn soát.
- "Vai không gọi vai", "không đặt `name`" chỉ còn là luật trong `agent-topology.md`, không còn chặn cứng.

## Giữ

- `bun-run.sh` (skill read-guard): chuyển sang `tools/`, bỏ hẳn `.claude/hooks/`.
- Bỏ luôn `tools/codex-agents-sync.sh` và bộ sinh `AGENTS.md` (anh: "sửa trực tiếp vào AGENTS.md"). `AGENTS.md`, `.codex/agents/*.toml` giờ viết tay; sửa luật chung hay rule thì sửa tay cả hai phía.
- Hook toàn cục ở `~/.claude/settings.json` (Orca, `codegraph prompt-hook`): ngoài brain, Orca tự ghi lại.

## Bỏ luôn `knowledge/` (07/12/2026, anh chọn "xoá sạch tất cả")

Xoá `knowledge/` (`profile.md`, `design/` 4 DESIGN.md, `lessons/` 68 bài, `repos/` 3 file), skill `brain-lesson`,
`brain-load`, `brain-doctor/scripts/selftest.sh`. Định tuyến tri thức còn hai kênh: `.claude/rules/` và `memory/`.
Kise bỏ `$DM`: không còn DESIGN.md chung, quyết định màu/chữ ghi trong `BRIEF.md` từng màn.
Còn trỏ tới `knowledge/design/` mà không sửa: `30-projects/booking-redesign-polaris2/README.md`,
`30-projects/polaris-library/pipeline/tokens.mjs` (sẽ hỏng khi chạy). Lấy lại bằng git.

## Chỉ còn memory (07/12/2026, anh: "giờ chỉ dùng memory thôi, không dùng lesson hay knowledge nữa")

Tri thức agent cần nhớ chỉ vào `memory/` qua skill `brain-memory`; luật cố định vẫn ở `.claude/rules/`. Đã gỡ mọi chỉ dẫn ghi hoặc đọc bài học trong skill, agent, README (trích mã `L-…` trong `brain-rules`, `brain-flow`, `brain-playwright`, doctor; hàm `check_lesson` trong `format.sh`).

## Codex nạp memory bằng hook SessionStart (07/12/2026, anh: "dùng hook để nhét nhé")

Học cách Orca nạp bot: Orca đọc `MEMORY.md` lúc mở phiên rồi nhét vào ngữ cảnh. Brain làm tương tự cho Codex bằng một hook duy nhất: `.codex/hooks.json` → `tools/codex-memory-hook.sh` in `memory/MEMORY.md` thành `additionalContext`. Gỡ service `codex-memory-sync` (kẹt từ 16/11 vì chỉ nhận Codex 0.167) và tắt memory native ở cả `~/.codex` lẫn home Codex của Orca (bản lưu `~/.codex/config.toml.bak-truoc-hook-memory-20261207`). Mỗi `CODEX_HOME` phải trust hook qua `/hooks`.

## Rule còn 2 (07/12/2026)

Xoá `codegraph.md` (trùng `~/.claude/CLAUDE.md`) và 6 rule quy ước code app ( glob `paths:` tính từ gốc brain nên không bao giờ khớp file repo app thêm bằng `--add-dir` — đã thử). Còn `memory-protocol.md`, `agent-topology.md`; bản chép trong `AGENTS.md` cắt theo.

## Codex nạp rule qua hook (07/12/2026, anh: "thêm hook để codex cũng nạp được rules giống claude")

`tools/codex-memory-hook.sh` in thêm `.claude/rules/*.md` không khai `paths:` (bỏ frontmatter, comment HTML) trước mục lục memory. Bỏ bản chép tay hai rule trong `AGENTS.md` (21 KB → 5,3 KB). Dòng khai trong `.codex/hooks.json` giữ nguyên nên không phải trust lại. Rule có `paths:` chưa có đường nạp ở Codex.
