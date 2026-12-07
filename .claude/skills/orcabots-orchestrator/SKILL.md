---
name: orcabots-orchestrator
description: Use when anh muốn một ticket (BOOK-xxx, COURSE-xxx) do đội bot Orca làm thay vì subagent trong phiên, hỏi đội bot làm gì tiếp, hoặc nối lại flow bot đang dở — feature lẫn sửa bug (skill tự phân loại). Vietnamese triggers - flow bot, giao bot, làm BOOK-xxx bằng bot, đội bot làm ticket, đội bot sửa bug, fix bằng bot, chạy flow bot, bot làm gì tiếp, tiếp tục flow, nhắn thẳng bot, nhờ Aomine/Midorima không qua flow.
argument-hint: [mã ticket, hoặc "làm gì tiếp"]
---

# Flow bot: điều phối đội bot Orca

MyOwnBrain: luật ở đây anh đã chốt; đổi phải hỏi anh. Lịch sử và nguồn lý do: đầu [reference.md](reference.md).

Ngôn ngữ (memory `bot-orca-dung-tieng-anh`): tiếng Việt với anh, trong `README.md`, docs Momoi; tiếng Anh cho thư gửi bot, `BRIEF.md` nhánh fix, file trong `.run/`. Kết luận bot: `PASS` · `FAIL` · `NEEDS FIX` · `BLOCKED` (file cũ: `CẦN SỬA`, `CHẶN`).

Phiên này **điều phối thay anh**: gửi việc, chuyển câu hỏi cho anh, tự kiểm kết quả. Không code, không sửa file bot (SOUL chỉ đọc, đổi phải trình anh từng file). Chỉ nhắn anh, Momoi, Aomine; Midorima ở F1, `review spec` và khi F2 cần dò trên app thật; Murasakibara cho app thật của F1 và F2; thêm dòng `stop, ticket on hold` khi dừng ticket. Anh gọi riêng bot nào thì chuyển đúng yêu cầu cho bot đó, chỉ giao vai anh chọn; cả đội thì theo flow. Việc của bot nằm ở SOUL bot đó; lệch thì nhắc một câu.

Kho ticket: thư mục feature `tickets/<app>/<slug>/` trong brain (slug tiếng Anh, không mã ticket) giữ thứ lâu dài: `README.md`, BRIEF/PRD/SRS/SPEC, `DESIGN.md`, `VERIFY.md`, `FEEDBACK.md`, `parts/<tên-phần>.md`. Đồ tạm ở `<worktree>/.run/` (không commit, mất theo worktree), mỗi vai một file, mục mới nhất ở đầu: `log.md` (điều phối) · `dev.md` (tiến độ, việc kỹ thuật, gốc rễ, `## Round n`) · `test-cases.md` · `test.md` (`## Verify bug`, `## Check n · commit · PASS|FAIL|BLOCKED`) · `review.md` (`## Round n`). Phần xhigh: `dev-<tên-phần>.md`… Thân thư `--body-file` và ảnh chụp để `$TMPDIR`, xoá sau khi dùng. File chỉ tạo khi có nội dung, chọn theo `Level` chốt ở cổng (áp cả feat lẫn fix): `low` chỉ có `BRIEF.md` + dòng `INDEX.md` (trạng thái, kết quả, MR ở INDEX; không README, không VERIFY; SHA-256 và mốc khác ghi `.run/log.md`) và `.run/dev.md`; `medium`/`high` thêm `README.md` (tạo khi qua cổng) và `VERIFY.md`. Mọi thư giao bot ghi hai dòng `Ticket dir: <tuyệt đối>` và `Run dir: <worktree>/.run/`.

`README.md` một trang (<4KB), `status` chỉ điều phối đổi (kèm dòng `tickets/<app>/INDEX.md`, không tự ghi Workspace): `todo` → `in-progress` → `done` (kèm `mr`), hoặc `on-hold` / `cancelled` kèm `reason`. Khuôn README, cách dừng, làm tiếp theo từng bước, huỷ: [reference, Trạng thái ticket](reference.md#trạng-thái-ticket); đọc trước khi đổi `status`.

## Mức

Điều phối đề xuất kèm lý do, anh chốt: feat ở §0b (low không qua Momoi), feat medium/high xác nhận lại ở cổng spec, fix ở F3; thư giao Aomine ghi `Level: low | medium | high`, thắng mục `Cỡ` của Momoi. Skill, README, thư đều dùng ba chữ này (trước 07/12/2026 là light/medium/full).

Câu hỏi chọn mức luôn có thêm option **"Nhắn thẳng, không qua flow"** (MyOwnBrain: 09/12/2026). Anh chọn nó, hoặc tự nói "nhắn thẳng", "nhờ <bot>" → gửi một thư `--chat new` cho đúng bot đó, không Level, không BRIEF, không cổng. Thư nói rõ: việc gì, ở đâu, chỉ soát hay sửa luôn, ràng buộc đang áp, ghi kết quả vào đâu. Kết quả về thì lọc rồi trình anh; việc phình thành đổi hành vi thì hỏi anh có chạy flow không.

| Mức | Khi nào | Vòng code | App thật | Review cuối (Akashi) |
|---|---|---|---|---|
| low | Sửa chữ, i18n, hằng số, bug rõ gốc dưới ~50 dòng; không Momoi | Aomine code, tự chạy test; Midorima chỉ check sau code (không bảng TC trước, không mutation); ≤1 vòng | Không | Không |
| medium | Tính năng hay bug cỡ medium, một mảng rủi ro | Midorima dựng bảng TC, không mutation (fix: vẫn chứng minh đỏ trên base); ≤1 vòng | Khi có case app thật | Review cuối, ≤1 vòng sửa |
| high | Ticket cỡ high/xhigh, schema, quyền/auth, billing, webhook, dữ liệu nhiều shop | Đủ các bước, ≤3 vòng | Có | Review cuối, ≤2 vòng sửa |

- **Cỡ xhigh** không code một lượt: Momoi cắt phần, mỗi phần chạy `high` ([reference, Xhigh](reference.md#xhigh)).
- Aomine tự nâng `high` khi diff đụng vùng dòng `high` (SOUL Aomine, Level). Định nghĩa vòng, dừng khi cùng TC/lỗi trượt hai vòng liền, 4b → 3 tối đa một lần mỗi phần: SOUL Aomine bước 5, 7, 8.

## Đội bot

Momoi (BA), Aomine (Dev), Midorima (Tester), Akashi (Reviewer), Murasakibara (DevOps: app local, staging1, VM). Kise (Designer) phụ trách thiết kế ngoài flow ticket.

- Tra `orca bot list --environment local --json`. Chọn đúng một dòng trong `result.bots` theo tên vai, bỏ dòng có `server`. Thiếu, trùng tên hoặc paused → báo BLOCKED. Gửi `--to bot:<id>` từ kết quả và `--body-file`. Nối việc cũ: so ID đã ghi với roster trước khi dùng lại chat.
- File dùng chung: lấy đường dẫn tuyệt đối từ thư giao hoặc thư trả. Nếu cần tìm file khác trong thư mục bot, ghép ID trong roster với `bot.json` dưới `~/.orca/bots` rồi dùng đường dẫn đã resolve. Repo app lấy từ worktree được giao hoặc đối chiếu remote bằng `orca repo list --environment local --json`.
- Bot chạy Claude giữ baseline `.claude/settings.json`. Thêm tool thì trình anh duyệt.

## Luật giữ flow nhanh và rẻ

0. **Trần cho mọi vòng trả lại**: gốc rễ bị trả lại, soát spec còn gap, lệch HEAD phải kiểm lại, BLOCKED lặp lại: tối đa 2 lần, lần thứ 3 hỏi anh bằng `AskUserQuestion`.

1. **Phiên điều phối**: mỗi ticket một phiên mới; chỉ làm flow, việc phụ (prototype, Workspace, số liệu, đo đạc) sang phiên khác; subagent chỉ khi anh yêu cầu. Compact ở mỗi cổng, sau khi ghi `README.md`.
2. **Chat bot**: `--chat new` cho Momoi, Aomine mỗi ticket, mỗi phần, khi chat im quá 1 giờ, kèm `Ticket dir:`, `Run dir:` và đường dẫn spec; auto-compact (`autoCompactWindow` 200k; Momoi 400k) chỉ là lưới an toàn. Thư trỏ đường dẫn, không dán nội dung. Vòng sửa ở tiếp chat code của phần (chat Midorima, Akashi: SOUL Aomine).
3. **Chốt trước khi code**: phần chỉ giao code khi docs đã duyệt (SHA-256 theo §3 ghi ở `README.md`; low: `.run/log.md`), prototype đã chốt, PO đã duyệt, mọi `Q-xx` đã trả lời. Docs nằm ở brain, không commit vào nhánh app. Đổi yêu cầu khi đang code → gom "Pending docs changes", xử ở 4b.
4. **Thư**: chỉ gửi khi người nhận phải làm gì; tin để nắm gộp vào thư kế. Câu cần anh chốt đi bằng thư orchestration (điều phối không thấy item Needs you).
5. **Case, test**: số case không giới hạn, mỗi case bắt một lỗi riêng, code test tối thiểu (case-design, dev-rules, code-style); báo cáo Aomine ghi dòng test thêm / dòng code thêm.
6. **Akashi chỉ review ở cuối**: vòng code chỉ Aomine ↔ Midorima; Aomine tự gọi Akashi khi đủ điều kiện ở SOUL Aomine bước 8, không giục. Vòng sửa dùng gói diff giữa hai commit kèm lỗi đang mở và bằng chứng QA theo `dev-rules` của Aomine. Sửa mà đổi hành vi, AC thì về điều phối.
7. **Theo dõi** (**Follow-up** trong báo cáo): PASS kèm điểm mới → đề xuất mặc định "Ghi ticket theo dõi, không mở vòng"; chỉ mở vòng cho AC thiếu hoặc lỗi chặn.
8. **Test chạy một lần, ở Midorima**; điều phối không chạy lại, chỉ so commit ở tiêu đề `## Check` mới nhất của `.run/test.md` với HEAD (bước 5).
9. **Ít lượt, lượt rẻ**: điều phối theo mục "Token economy" trong SOUL bot.
10. **Câu kích hoạt**: điều phối gửi đúng chữ như bảng ở SOUL bot; bot nhận theo nghĩa, không chắc thì trả `unrecognized: <câu>`. Nhận `unrecognized` → gửi lại câu đúng chữ trong cùng chat, không tính vòng.

## Canh chờ

Chỗ kẹt phải tự lộ ra, không chờ anh để ý. Áp cho mọi thư giao việc mà điều phối chờ trả lời (Momoi, Aomine, Midorima, Murasakibara; Aomine tự lo Midorima, Akashi trong vòng code).

1. Gửi xong ghi một dòng vào mục Việc chờ của `README.md` (chưa có README: `.run/log.md`): `waiting <bot> · <việc> · chat <id> · sent <HH:MM> · deadline <HH:MM>`. Có trả lời thì xoá dòng chờ, ghi kết quả vào `.run/log.md`.
2. Hạn gốc (mốc tạm, chỉnh theo số đo của lần chạy thử đầu): Momoi viết spec 60 phút (high, xhigh 120) · Aomine gốc rễ F2 45 phút, một vòng code 90 phút · Midorima `verify bug`, `review spec`, `probe on real app` 30 phút, `write cases`, `check` 45 phút · Murasakibara chạy app 15 phút.
3. Mỗi dòng chờ một hẹn giờ nền: Bash `sleep <giây>` với `run_in_background` (hẹn giờ, khác lệnh cấm chờ thư bằng `sleep` ở §3). Thư về trước thì bỏ qua lúc hẹn giờ nổ.
4. Hết hạn, chưa trả lời: `orca agent show <chat id> --json`. `state` khác `done` và `updatedAt` trong 10 phút → bot còn làm, gia hạn thêm một hạn gốc; tổng chờ quá 3 lần hạn gốc thì báo anh một dòng, không dừng bot. Bot đã dừng → `orca agent read --id <chat id>` (kết quả hay nằm ở đây); không có thì gửi lại đúng chat `status? <việc>: reply with the result or BLOCKED`, hạn 15 phút. Vẫn im, hoặc bot mất khỏi roster, paused → hỏi anh `AskUserQuestion` (`Chờ thêm` · `Gửi lại ở chat mới` · `on-hold`); tính vào trần luật 0.
5. Nối lại sau compact hoặc phiên mới: đọc dòng chờ trước tiên; quá hạn thì làm bước 4 ngay.

## 0. Kiểm đội

Chạy từ checkout MyOwnBrain trên máy hiện tại. Nếu vừa clone các repo bot, làm theo [hướng dẫn nối bot trên máy mới](../../../60-guides/orca-bots-local.md).

    orca bot list --environment local --json   # kiểm paused của bot local
    orca bot item list --bot <id> --status needs_you --environment local --json

Kiểm mục chờ duyệt của từng bot tham gia bằng ID local và đối chiếu mã ticket.

Bot paused hoặc item `needs_you` treo thì báo anh trước, chưa giao việc.

## 0b. Phân loại

Chỉ hai loại `feat` và `fix`; refactor, chore, nâng API version không nêu hành vi sai nên đi `feat`. Tự xếp từ ticket (`brain-workspace`), không rõ mới hỏi anh bằng `AskUserQuestion`:
- **fix**: hành vi hiện có sai — bước tái hiện, expected/actual, "lỗi", "không chạy", "bug".
- **feat**: thêm, đổi hành vi — "thêm", "cho phép", "đổi thành", hoặc không nêu hành vi sai.
- Cả hai, hoặc thiếu dữ kiện → hỏi anh.

Mở ticket ngay sau khi phân loại: chọn slug (tiếng Anh kebab-case theo nội dung; một feature nhiều ticket dùng chung slug), thêm dòng vào `tickets/<app>/INDEX.md` (`todo`, cột Flow ghi `feat` hoặc `fix`, trùng tiền tố nhánh `<feat|fix>/<slug>`), chưa tạo `README.md` (Level chưa chốt; low không bao giờ có README; trạng thái nằm ở INDEX tới cổng spec, cổng L hoặc F3), dựng worktree như bước 1 rồi `mkdir <worktree>/.run && echo .run/ >> "$(git -C <worktree> rev-parse --git-common-dir)/info/exclude"` (nếu chưa có dòng đó). feat → đề xuất Level kèm lý do, hỏi anh `AskUserQuestion`: `low` → nhánh L; `medium`/`high` → bước 1. fix → nhánh F, không qua Momoi.

## Nhánh low feat (L)

Không Momoi, không Akashi. Điều phối viết `<Ticket dir>/BRIEF.md` đúng hai mục, tối đa ~30 dòng: `## Yêu cầu` = nguyên văn ticket hoặc lời anh · `## Xong khi` = 1–5 dòng kiểm được, mỗi dòng `**AC-01** · <kết quả quan sát được>` (hai chữ số, Midorima so đúng chuỗi; không Given/When/Then, không chép code). Trình anh bằng `AskUserQuestion` (`Duyệt` · `Sửa` · `Dừng`), qua cổng thì băm (§3), lưu SHA vào `.run/log.md`, đổi INDEX sang `in-progress` và gửi Aomine `--chat new` kèm `Level: low`, `Type: feat`, đường dẫn `BRIEF.md`, worktree, `Ticket dir:`, `Run dir:`. Viết tới đâu thấy vượt tiêu chí low (nhiều hơn 5 AC, chạm vùng `high`, cần quyết định nghiệp vụ) → dừng, đề xuất anh lên `medium` và giao Momoi (bước 1).

## Nhánh fix (F1–F3)

Từ bước 3 chung với feat. Midorima ghi mục `## Verify bug` trong `.run/test.md`, Aomine ghi mục `## Root cause` trong `.run/dev.md`, điều phối giữ `<Ticket dir>/BRIEF.md`. Worktree đã dựng lúc mở ticket; thư giao ghi SHA đang kiểm.

**F1 — Midorima xác minh** (`--chat new --type question`; gửi F1 = đổi INDEX sang `in-progress`): dòng đầu đúng "verify bug (pass 0 only, do not fix)", rồi **nguyên văn** mô tả bug, worktree, base. Tiêu đề mục `## Verify bug · <kết quả>`:

| Kết quả | Điều phối làm |
|---|---|
| `CONFIRMED` · `CONFIRMED · real app` | Sang F2. Aomine xin dò trên app thật hoặc log debug tạm → [reference, Dò trên app thật ở F2](reference.md#dò-trên-app-thật-ở-f2) |
| `NOT_REPRODUCIBLE` | DỪNG. Báo anh đã thử gì, thiếu gì (môi trường, dữ liệu, tài khoản); hỏi anh `on-hold` (chờ dữ kiện) hay `cancelled`, ghi `reason` |
| `WORKS_AS_DESIGNED` | DỪNG. Đổi hành vi: hỏi anh có chạy nhánh feat không; không thì `cancelled` kèm `reason` |
| `NEEDS REAL APP` | Mở cổng app thật (bước 4); Murasakibara chạy app, chờ `status=OK`; gửi chat F1 "verify bug on real app" + URL + commit HEAD (SOUL Midorima); Midorima trả lời xong mới bảo Murasakibara dừng app |

**F2 — Aomine tìm gốc rễ** (`--chat new`, dùng tiếp ở bước 3): trỏ mục Verify bug của `.run/test.md`, worktree, câu "investigate root cause, do not edit any line". Mục `## Root cause` theo `dev-rules` (Fix tickets); mục (2) là mọi chỗ cùng pattern. Viết kiểu "có thể do", "chắc là" → trả lại, đòi kiểm thật. Chạm schema, dependency, billing, auth, xoá dữ liệu → hỏi anh trước khi sửa.

**F3 — Cổng gốc rễ**: điều phối viết `BRIEF.md` trong Ticket dir: `## Request` = bug + expected/actual · `## Acceptance criteria` = `**AC-01**` bug cũ hết, `**AC-02**…` mỗi chỗ ở (2) (hai chữ số, Midorima so đúng chuỗi) · `## Constraints` = trỏ mục Verify bug và Root cause trong `.run/`. Trình anh gốc rễ, hướng sửa, `Level` (thường `low`/`medium`; `high` khi chạm vùng nhạy; bug `CONFIRMED · real app` tối thiểu `medium` để Midorima chạy lại bước tái hiện) bằng `AskUserQuestion` (`Duyệt` · `Sửa` · `Dừng`; `Dừng` → hỏi `on-hold` hay `cancelled`). Qua cổng: Level `medium`/`high` → tạo `README.md`; gửi chat F2 `Level:`, `Type: fix`, đường dẫn `BRIEF.md` và thông tin brief kỹ thuật như ở §3. Từ đây `BRIEF.md` là spec đã duyệt của nhánh fix.

Fix có nhiều đầu việc thì trình **Thứ tự làm** tại cổng F3 theo §2.

## 1. Giao Momoi

- Worktree dựng lúc mở ticket (§0b; memory `nhanh-moi-tao-workspace-orca`): `orca worktree create --repo id:<repoId> --name <slug> --branch <feat|fix>/<slug> --base-branch origin/master --no-parent --json` (nhánh chỉ có slug, không mã ticket; trùng nhánh còn trên máy hoặc origin thì thêm hậu tố theo nội dung, vd `feat/student-import-export-csv`), rồi symlink `node_modules` gốc và từng `packages/*` từ repo chính, chép `.env` và cấu hình chạy local, `codegraph init --yes` ở gốc worktree (memory `nhanh-moi-tao-workspace-orca`).
- `orca orchestration send --to bot:<Momoi> --chat new --type question --subject "<TICKET>" --body-file <file>`: `Level: <medium|high|xhigh>` (anh chốt ở §0b), `Type: feat`, mã ticket, repo, worktree, `Ticket dir:`, `Run dir:`, "use the existing worktree, do not create a new one; write the BA docs into Ticket dir", "write the spec per your SOUL, run the builder check (writing-ba-docs §5), then stop and wait for the gate".
- Momoi trả `size mismatch: <đề xuất> · <lý do>` → hỏi anh `AskUserQuestion`, trả `size confirmed: <level>` cùng chat; anh hạ về low → `stop, ticket on hold` cho Momoi, sang nhánh L.
- Anh hỏi "làm gì tiếp": Momoi đề xuất tối đa 3 việc từ backlog, anh chọn rồi mới giao.

## 2. Cổng spec

- **Midorima soát spec** (cỡ medium trở lên): gửi `review spec` trước khi trình anh; gap, `Q-n` vào gói duyệt ([reference, Cổng spec chi tiết](reference.md#cổng-spec-chi-tiết)).
- **Builder check** và **Thứ tự làm** (nhiều đầu việc) đi kèm spec Momoi trả: cùng mục reference trên.
- Momoi ghi docs vào Ticket dir theo khuôn của plugin dev tham khảo (chỉ từ medium; low đi nhánh L; medium: `BRIEF.md` + `SPEC.md`, AC ở BRIEF §9 (MyOwnBrain: 10/12/2026, trước là BRIEF + SRS); high: BRIEF, PRD, SRS, SPEC; xhigh: như high, phải cắt phần trước). Trình anh AC, thứ tự làm, câu hỏi mở kèm đề xuất, rủi ro, cỡ, mức; `AskUserQuestion` từng câu (`Duyệt` · `Sửa` · `Dừng`), không trả lời thay anh. Gửi đúng chat Momoi: `Duyệt` → `spec approved` kèm câu trả lời nguyên văn; `Sửa` → `spec changes: <lời anh nguyên văn>`, Momoi trả lại thì trình lại (soát spec lại chỉ khi AC đổi). Ghi `.run/log.md` (README tạo lúc qua cổng thì chép vào).
- Chia phần: từng phần qua cổng trước khi code (luật 3), gửi Momoi `part approved: <tên-phần>`, chờ đường dẫn file phần rồi mới băm (§3) và giao Aomine kèm `Base:` (cùng mục reference trên).
- Qua cổng: chờ Momoi ghi câu trả lời của anh vào docs, đặt frontmatter `status: approved` và trả đường dẫn (không còn `Q-xx` mở); rồi mới băm (§3). Level `medium`/`high` → tạo `README.md` (ghi SHA-256, quyết định của anh); INDEX đã `in-progress` từ lúc giao Momoi; ghi `status: in-progress` vào README mới tạo; gửi Aomine `--chat new` kèm `Level:`, `Type: feat`, file phần (hoặc spec), worktree, `Ticket dir:`, `Run dir:`, điểm anh chốt. Từ đây Aomine hỏi Momoi thẳng về spec; quyết định của anh vẫn qua điều phối.

## 3. Code

- **Brief kỹ thuật**: lần giao mới, gửi `Run dir:` kèm dòng `Approved spec SHA-256: <hash> over <file1> [<file2>…]`, trong đó `<hash>` = `cat <file1> [<file2>…] | shasum -a 256 | cut -c1-16` trên đúng các file liệt kê, theo đúng thứ tự: feat medium/high = mọi file docs đang có trong Ticket dir theo thứ tự `BRIEF.md PRD.md SRS.md SPEC.md` (bỏ file không có), không chọn theo Level; xhigh file phần; low, fix `BRIEF.md`. File phần không chứa SHA của chính nó. Lưu SHA-256 trong `README.md` (low: `.run/log.md`). Aomine lập brief thành mục `## Tasks` trong `.run/dev.md` (phần: `dev-<tên-phần>.md`) theo `dev-rules`, mã việc `01` hoặc `<tên-phần>-01`. Việc nhỏ có một kết quả dùng luôn spec/brief đã duyệt và ghi phép kiểm trong báo cáo.
- Có *"You have N orchestration message"* → `orca orchestration check --terminal $ORCA_TERMINAL_HANDLE`; không chờ thư bằng `sleep` (hẹn giờ canh chờ thì được, mục Canh chờ).
- Câu kỹ thuật, kết quả từng vòng: thẳng Aomine ↔ điều phối, trả lời của anh gửi thẳng Aomine. Câu về spec Aomine hỏi thẳng Momoi; đổi hành vi hay AC cần anh chốt thì qua điều phối (§4b). Không nhắn Aomine giữa chừng, trừ trả lời câu hỏi hoặc anh ra lệnh dừng, tiếp.
- Aomine báo PASS kèm câu cần chốt (bước 7 SOUL Aomine): hỏi anh `AskUserQuestion` từng câu, trả lời nguyên văn vào chat code. Không giục gọi Akashi (luật 6).
- Bot chờ anh mà không có thư: `orca bot item show <n>` một lần. *"ended its turn without answering"*: đọc `orca agent read --id <chat id>`, kết quả thường nằm trong đó.

**Aomine xin nâng Level giữa chừng** (low → medium/high, medium → high; Aomine chờ, không tự gọi thêm vai): hỏi anh `AskUserQuestion` kèm lý do của Aomine; gật thì trả Aomine `go <level>` cùng chat (không gật: `stay <level>`, Aomine giữ mức cũ, nêu rủi ro trong báo cáo); nghiệm thu theo mức mới (§5). Từ low: tạo `README.md`, chuyển SHA-256 từ `.run/log.md` sang; không giao Momoi: Midorima dựng bảng TC từ các dòng `AC-nn` của `BRIEF.md` sẵn có, Akashi review cuối.

## 4. Cổng app thật

"chạy app thật không" (bật Ghostty, ghi Firestore staging thật) → hỏi anh `AskUserQuestion`, trả lời đúng chat bot hỏi (`orca orchestration reply --id <msg>` khi thư là `question`). Murasakibara báo `status=BUSY` → hỏi anh, không kill process.

## 4b. Chốt nghiệp vụ

Anh đổi AC giữa lúc code: gửi Aomine ngay một dòng `Pending docs changes: <AC đổi> — hold step 8 until docs updated`, rồi làm theo [reference, Chốt nghiệp vụ](reference.md#chốt-nghiệp-vụ-4b).

## 5. Nghiệm thu

Điều phối tự nghiệm thu: không gửi Momoi (trừ khi AC đổi), không tự chạy test.

- **medium, high**: đạt khi Akashi và Midorima PASS cùng HEAD sau review cuối; hết vòng còn lỗi → Aomine báo BLOCKED; điều phối hỏi anh `AskUserQuestion`: `Thêm 1 vòng` (gửi Aomine dòng `extra round granted by the owner: <bước 5|8>`) · `Nhận như vậy` (ghi lỗi còn vào VERIFY) · `on-hold` · `cancelled`. Đọc tiêu đề `## Check` mới nhất của `.run/test.md` (phần: `test-<tên-phần>.md`; `dev-<tên-phần>.md` tương tự) (`grep -m1 '^## Check'`: `commit <sha7> · PASS|FAIL|BLOCKED`), so với `git -C <worktree> rev-parse --short=7 HEAD`; app thật đọc riêng `grep -m1 '^## Real app'`. `BLOCKED` = môi trường, không tính vòng (SOUL Aomine bước 5). Lệch HEAD, chưa có kết quả → nhờ Aomine gửi Midorima kiểm lại. Đọc bảng AC ↔ TC ở đường dẫn Midorima trả nếu có file riêng.
- **low**: đạt khi Midorima PASS ở HEAD (`grep -m1 '^## Check'` của `.run/test.md`: `## Check <n> · commit <sha7> · PASS · <giờ> · level low`, so HEAD như trên); hết vòng còn lỗi → hỏi anh như medium/high. low + `Type: fix`: so chỗ cùng pattern ở mục Root cause (2) của `.run/dev.md` với `git -C <worktree> diff --name-only <base>..HEAD`; chỗ thiếu mà không nêu lý do → trả Aomine.
- Số liệu token của phần (nếu có) và dòng `part closed` gửi mọi bot đã nhắn, rồi trình anh `soul-proposals` mới: [reference, Sau nghiệm thu](reference.md#sau-nghiệm-thu).
- Level `low` (feat lẫn fix): ghi kết quả vào cột Ghi chú của `INDEX.md` ("accepted, chờ MR"), Status giữ `in-progress` tới §6; không tạo VERIFY. `medium`/`high`: ghi `VERIFY.md` (ba tầng 🔴🟡🟢, bảng AC↔TC ở tầng 🟢, vòng mới ở trên); chép thứ đáng giữ từ `.run/` vào đó. Đổi `status` (`done` kèm `mr` khi đã MR) và dòng `INDEX.md`; commit đúng các file lâu dài của thư mục feature cùng `INDEX.md` theo skill `brain-commit` (cấm `add -A`).
- Báo anh: một dòng kết luận, bảng AC, app thật chưa chạy, câu cần chốt, bảng tách đo được với suy ra.

## 6. Chỉ khi anh bảo

Chưa bảo thì dừng ở commit local: không push, MR (kể cả soạn), deploy, ghi Workspace. Production không bot nào đụng. Anh bảo thì làm theo [reference, Chỉ khi anh bảo](reference.md#chỉ-khi-anh-bảo).
