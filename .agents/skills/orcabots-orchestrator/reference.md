# Flow bot: chi tiết

Phần ít dùng của skill [orcabots-orchestrator](SKILL.md), tách ra 07/12/2026 để file chính chỉ giữ luồng chính. Luật ở đây anh đã chốt như ở file chính; đổi phải hỏi anh.

MyOwnBrain: tạo 23/11/2026 (tên cũ `brain-flow-bot`, đổi thành `orcabots-orchestrator` 07/12/2026), chưng cất 01/12/2026, rút gọn 04/12/2026; 07/12/2026 đổi sang kho ticket `tickets/<app>/<slug>/` + `<worktree>/.run/`, cùng ngày gọn lại: file chỉ sinh khi có nội dung, `.run/` mỗi vai một file (`70-decisions/2026-12-07-kho-ticket-tap-trung-trong-brain.md`); 07/12/2026 anh bỏ `tools/orca-bots-check.py`, ngân sách SOUL/skill tự đo bằng `wc -c`; cùng ngày tách phần ít dùng sang [reference.md](reference.md), thêm luật canh chờ và câu kích hoạt nhận theo nghĩa. 18/12/2026 anh chốt chuyển sang GitHub (`gh pr create`), bỏ trường `jira` và ghi Workspace; 19/12/2026 trường `mr` → `pr`, trigger `mr opened` → `pr opened`, khớp SOUL các bot. Luật ở đây anh đã chốt; đổi phải hỏi anh.

Mục lục: [Trạng thái ticket](#trạng-thái-ticket) · [Dò trên app thật ở F2](#dò-trên-app-thật-ở-f2) · [Cổng spec chi tiết](#cổng-spec-chi-tiết) · [Xhigh](#xhigh) · [Chốt nghiệp vụ (4b)](#chốt-nghiệp-vụ-4b) · [Sau nghiệm thu](#sau-nghiệm-thu) · [Chỉ khi anh bảo](#chỉ-khi-anh-bảo)

## Trạng thái ticket

`README.md`, **một trang** (<4KB): frontmatter `app`, `status`, `since`, `worktree`, `pr` (+ `reason`, `resume_when` khi cần); Bước hiện tại; Hiện tại (HEAD, từng phần, SHA-256 spec đã duyệt, dòng tóm tắt `n/m done` chép từ dòng 2 của `.run/dev.md` khi qua cổng); Việc chờ; Bot (id, chat). Chỉ sửa phần đổi, nối lại sau compact từ đây. Mỗi sự kiện một dòng vào `.run/log.md` (giờ, commit, quyết định nguyên văn của anh); quyết định của anh chép thêm vào README.

`status` chỉ điều phối đổi, theo lời anh hoặc khi qua cổng, đồng thời sửa dòng trong `tickets/<app>/INDEX.md`. `todo` → `in-progress` (giao việc đầu) → `done` (kèm `pr`). `on-hold` (kèm `reason`, `resume_when`; chưa có README thì ghi ở cột Ghi chú `INDEX.md`): gửi dòng `stop, ticket on hold` vào chat điều phối đã mở: Aomine (Aomine tự chuyển tiếp cho Midorima, Akashi, Murasakibara của vòng code), Momoi nếu đang ở bước spec, Midorima/Murasakibara nếu điều phối mở (F1, review spec, dò app thật); ghi HEAD vào README hoặc `.run/log.md`, giữ worktree. **Làm tiếp** (`on-hold` → `in-progress`): kiểm worktree còn và HEAD khớp; `git fetch` xem master đã trôi bao xa; tính lại SHA-256 (§3), docs đổi thì qua 4b; mở chat mới theo bước đang dừng: trước cổng spec → Momoi, dòng `resume from spec` + `Ticket dir:`; F1 → Midorima, gửi lại thư F1; F2 (trước cổng gốc rễ) → Aomine, dòng "investigate root cause, do not edit any line" + `Run dir:`, worktree, không gửi `Level:`/SHA; đang code → Aomine kèm `Level:`, `Type:`, worktree, đường dẫn spec hoặc file phần, `Base:` của phần (nếu có), `Ticket dir:`, `Run dir:`, HEAD, dòng đầy đủ `Approved spec SHA-256: <hash> over <files>` và `resume from <bước>`; Aomine tự mở lại chat Midorima, Akashi. `cancelled` (kèm `reason`): bot dừng như trên, ghi đã làm tới đâu và vì sao bỏ vào `VERIFY.md` (low: cột Ghi chú `INDEX.md`); xoá worktree chỉ khi anh gật.

## Dò trên app thật ở F2

Áp khi F1 trả `CONFIRMED` · `CONFIRMED · real app` và Aomine (F2) xin dò trên app thật hoặc xin log debug tạm:

Aomine xin dò trên app thật → mở cổng bước 4; Murasakibara chạy app từ worktree; gửi Midorima dòng đầu `probe on real app` + URL + HEAD + các bước dò nguyên văn của Aomine; Midorima ghi `## Probe <n>` và trả lời; điều phối chép kết quả vào chat F2 rồi bảo Murasakibara dừng app. Có log debug tạm: anh gật trước; Aomine thêm log vào worktree (không commit, gắn `[DEBUG-xxxx]`) và báo xong rồi mới cho Murasakibara chạy app; chép cho Aomine cả `## Probe` lẫn đường dẫn log backend Murasakibara trả; Aomine gỡ log trước khi trả `## Root cause`

## Cổng spec chi tiết

- **Midorima soát spec** (cỡ medium trở lên): khi Momoi trả spec, gửi Midorima `--chat new --type question` dòng đầu `review spec`, kèm đường dẫn file chứa AC (medium: `BRIEF.md` + `SPEC.md`, MyOwnBrain: 10/12/2026; high/xhigh: `PRD.md` + `SRS.md` + `SPEC.md`), `Ticket dir:`, `Run dir:`. Midorima ghi `## Spec review` vào `.run/test.md`; gộp gap và `Q-n` của Midorima vào gói duyệt, gap cần sửa chữ thì gửi Momoi `spec review gaps: <đường dẫn test.md>` trước khi trình anh.
- **Builder check**: Momoi tự soát theo skill `writing-ba-docs` §5 (luật nằm một chỗ ở đó, không dán vào thư); kết quả một dòng trong báo cáo §6 của Momoi.
- **Thứ tự làm**: Momoi trỏ BRIEF §12 trong báo cáo (không chép); điều phối đưa vào gói duyệt. Ticket chỉ có một kết quả kiểm được: ghi kết quả và phép kiểm trong tóm tắt.
- Chia phần: từng phần qua cổng trước khi code (luật 3), thiếu thì giữ lại, không giao "để chạy song song". Phần qua cổng → gửi Momoi `part approved: <tên-phần>`; Momoi ghi **file phần** `<Ticket dir>/parts/<tên-phần>.md` (<20KB, FR/AC/quyết định, trỏ SRS/SPEC; tên theo nội dung, không A/B/C) và trả đường dẫn; chờ đường dẫn rồi mới băm (§3) và giao Aomine, kèm `Base:` = commit cuối của phần trước đã PASS (phần đầu: `origin/master`); mọi check và review của phần dùng base đó. Bot chỉ đọc file này. Midorima ghi case và kết quả `.run/test-cases-<tên-phần>.md`, `.run/test-<tên-phần>.md`.

## Xhigh

- **Cỡ xhigh** không code một lượt: Momoi cắt phần ≤ high (mỗi phần có AC, file phần, file case, review cuối riêng); không giao nguyên xhigh cho Aomine. `Level` dùng chung tên với cỡ docs: mặc định Level = cỡ, xhigh không có Level riêng mà mỗi phần chạy `high`; bảng ở `templates.md` mục 1 của skill `writing-ba-docs` (chỉ còn bản của Momoi, trong bot home của Momoi).

## Chốt nghiệp vụ (4b)

Anh đổi AC giữa lúc code: gửi Aomine ngay một dòng `Pending docs changes: <AC đổi> — hold step 8 until docs updated` (ngoại lệ của luật không nhắn giữa chừng). feat → gửi Momoi `docs change: <AC/D> — <lời anh nguyên văn>`, Momoi sửa spec và file phần ngay rồi trả đường dẫn; fix, low → điều phối sửa `BRIEF.md`. Băm lại (§3), gửi Aomine `docs updated: <đường dẫn>` kèm dòng `Approved spec SHA-256:` mới. Cập nhật SHA-256 trong `README.md`. Aomine sửa brief và kiểm lại đầu việc bị ảnh hưởng theo SOUL bước 2, 7. Xử xong "Pending docs changes" mới review cuối.

## Sau nghiệm thu

- Khi tool có số liệu token của phần vừa xong, chép bảng vào `.run/log.md`. Với transcript Claude Code, có thể dùng:

      python3 tools/flow-bot-usage.py --from "<giờ giao>" --to "<giờ xong>" --chat <id-chat-Orca>

  Lặp `--chat` cho mỗi chat của phần; bỏ lọc chỉ khi đo cả đội. Mốc 01–03/12: TB 200–400k ngữ cảnh mỗi lượt, 2.370 lượt, 737 Mtok / 3 ngày. Bot TB trên 150k hoặc có lượt quá 250k → xem compact có chạy, chat có mở mới theo phần không.
- Gửi dòng `part closed <app>/<slug>[/<tên-phần>] since <giờ giao, giờ local>` (skill `self-improve`) cho mọi bot điều phối đã nhắn trong ticket: Momoi (nếu có), Aomine, Midorima ở F1 và `review spec`, Murasakibara nếu chạy app; Aomine tự gửi chat case và review của vòng code. Tìm `memory/journal/soul-proposals.md` trong thư mục của các bot tham gia theo ID. Đọc mục sau mốc lần trước (mốc chung cho mọi ticket: `tickets/soul-proposals-read.md`, mỗi bot một dòng ngày giờ mục cuối đã trình; cập nhật sau mỗi lượt), trình anh từng mục bằng `AskUserQuestion`, gật mới sửa (SOUL chmod 444 lại).

## Chỉ khi anh bảo

Chưa bảo thì dừng ở commit local, không làm gì trong bảng dưới, kể cả soạn MR.

| Việc | Cách |
|---|---|
| Push, PR | Trình nội dung PR qua `AskUserQuestion`, push, `gh pr create`; hoặc anh bảo Murasakibara (Murasakibara trả link PR cho người yêu cầu và hỏi anh ticket của ai: ticket điều phối mở thì anh dán link vào phiên điều phối; ticket anh giao thẳng Momoi thì Murasakibara gửi `pr opened <url>` cho Momoi). Có PR → `status: done`, `pr:` ở README và INDEX (low: INDEX), commit theo `brain-commit` |
| Deploy staging1 / VM | Murasakibara theo SOUL; VM qua bot devops. Anh đã ra lệnh thì bot gửi luôn, không hỏi duyệt lại, không thêm điều kiện "VM đang giữ nhánh khác thì dừng" |
| Production | Không bot nào đụng |
