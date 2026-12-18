---
name: brain-memory
description: Ghi memory về chủ brain (sở thích, cách làm việc) hoặc việc/dự án đang làm dở — bốn phép toán, cổng duyệt, luật liên kết, commit ngay sau khi ghi. Không dùng cho luật cố định (.claude/rules/) hay bẫy kỹ thuật (skill lesson). Vietnamese triggers - nhớ giúp anh, lưu lại cái này, ghi nhớ. Use when the user states a preference, corrects how you work, or shares an ongoing-project fact worth keeping.
allowed-tools: Read, Glob, Grep, Bash, Write, Edit, AskUserQuestion
---

# Ghi memory

Kênh này giữ thứ nói về **chủ brain** và **việc đang làm dở**. Ràng buộc luôn phải tuân thì viết vào `.claude/rules/`. Xem bảng định tuyến trong
`${CLAUDE_PROJECT_DIR}/.claude/rules/memory-protocol.md`.

## Bốn loại

| Loại | Chứa gì |
|---|---|
| `user` | Vai trò, chuyên môn, cách chủ brain thích làm việc |
| `feedback` | Chỗ chủ brain sửa lưng, và cách làm đã được xác nhận là đúng |
| `project` | Việc đang làm dở, deadline, quyết định đã chốt mà code không nói ra |
| `reference` | Chỗ tra cứu bên ngoài: ticket, dashboard, tài liệu |

## Đọc trước khi chọn phép

Đọc `MEMORY.md` và mọi topic file có `description` chạm chủ đề đang định ghi, trước khi chọn
phép. Không đọc thì mặc định sẽ chọn *Thêm*, đúng thứ luật dưới đây cấm.

## Bốn phép — chọn đúng một, nêu rõ đang chọn phép nào

**Thêm** · **Sửa** · **Xoá** · **Không làm gì**.

**Không làm gì là kết quả hợp lệ và thường gặp.** Đây là vế chống loãng mục lục, không phải
đường thoát khi lười. Chọn *thêm* trong khi đã có file cùng chủ đề thì phải nêu lý do vì sao
không sửa file đó.

## Ba luật

**Liên kết và tiến hoá.** Mỗi memory mới trỏ `[[tên]]` sang memory liên quan.
Thông tin mới mâu thuẫn với memory cũ thì **sửa file cũ**, không đẻ file thứ hai.

**Ghi lại chuyển biến.** Một sự thật đổi thì giữ đúng một dòng: trước đó là gì, đổi ngày nào.
Ghi đè thẳng làm mất thông tin rằng đã có chuyển biến, và đó là cách một memory trở thành
sai một cách tự tin.

**Không chép từ kênh khác.** Danh sách thứ phải bỏ qua nằm ở
`${CLAUDE_PROJECT_DIR}/.claude/rules/memory-protocol.md` — đọc ở đó, đừng chép lại đây.

## Cổng duyệt — không có ngoại lệ

Soạn xong thì trình ra màn hình rồi **dừng**. Chưa được gật thì không ghi file nào.

**Bước 1 — in bản nháp** (đầu mục `[CHỜ DUYỆT]` giữ nguyên, `.claude/rules/memory-protocol.md` gọi đúng tên này):

    [CHỜ DUYỆT] định <phép> memory <tên file>:
    ---
    <nội dung y hệt sẽ ghi>
    ---
    Lý do: <1 câu>. Loại: <user|feedback|project|reference>. Liên kết: [[...]]

**Bước 2 — hỏi bằng `AskUserQuestion`**, một câu, đúng ba option, nội dung nháp đặt vào `preview`
của option đầu để người duyệt thấy bản sẽ ghi ngay cạnh nút bấm:

| Option | Làm gì |
|---|---|
| `Duyệt, ghi đúng bản này (khuyến nghị)` | ghi file, rồi chạy tiếp mục *Sau khi ghi* |
| `Sửa lại` | hỏi sửa gì (người dùng gõ ở ô "Other"), soạn lại, quay về bước 1 |
| `Bỏ, không ghi` | dừng, không đụng `memory/` |

Chỉ ghi khi câu trả lời là option đầu, và ghi **đúng bản đã duyệt**. Có sửa lại thì ghi bản sửa.
Câu hỏi gài trong văn xuôi bị chìm và không ai trả lời — đã xảy ra ở phiên `brain-fix`
(memory `hoi-quyet-dinh-bang-askuserquestion`), nên cổng này phải là nút bấm được.
Nền không có `AskUserQuestion` (Codex): chỉ in khuôn `[CHỜ DUYỆT]` rồi dừng, chờ chủ brain gõ
"duyệt" / "sửa" / "bỏ" — vẫn cấm tự ghi.

## Khuôn file

    ---
    name: <slug-kebab-case>
    description: <một dòng, dùng để quyết có đọc file này không>
    metadata:
      type: <user|feedback|project|reference>
    ---

    <nội dung. Với feedback và project thì kèm dòng **Vì sao:** và **Áp dụng thế nào:**>

Đặt tại `${CLAUDE_PROJECT_DIR}/memory/<slug>.md`.

## Sau khi ghi — bắt buộc

1. Thêm hoặc sửa **đúng một dòng** trong `MEMORY.md`: `- [Tiêu đề](file.md) — móc câu`. Chưa
   có file thì tạo mới, chỉ với đúng dòng đó — không thêm frontmatter, không thêm tiêu đề.
2. Chạy phép kiểm khuôn, thay `<file>` bằng file vừa ghi. Chưa chạy thì chưa được báo xong:

       zsh "${CLAUDE_PROJECT_DIR}/tools/memory-format.sh" <file>

   Nó bắt: thiếu trường frontmatter, `metadata.type` ngoài bốn loại, `name` lệch tên file, và
   số dòng con trỏ trong `MEMORY.md` khác 1. `LỖI` là exit 1, sửa rồi chạy lại. Dòng `xem` chỉ
   báo path tuyệt đối, tự phân loại: con trỏ thì sửa, lệnh trích nguyên văn thì giữ.

3. Đếm lại `MEMORY.md`. Quá **200 dòng** hoặc **25.600 byte** là phần dư **im lặng không được
   nạp** — `memory-format.sh` không bắt việc này, tự đếm bằng `wc -l -c memory/MEMORY.md`. Gần trần thì gộp dòng hoặc đẩy chi
   tiết xuống topic file, đừng để phình.

       wc -l -c "${CLAUDE_PROJECT_DIR}/memory/MEMORY.md"

4. Memory đi lên GitHub cùng repo (MyOwnBrain: 14/12/2026 remote chuyển sang GitHub.). Soát lại xem có lỡ ghi giá trị secret nào không.

5. **Commit ngay, cùng lượt.** Để sang lượt sau thì memory nằm lẫn trong cây làm việc của việc
   đang làm dở, rồi vào nhầm commit của người khác — hoặc không bao giờ vào commit nào.

   Chỉ **các file vừa đụng**, liệt kê tường minh — hai file memory. Không `git add -A`, không `git add memory/`:

       git add "${CLAUDE_PROJECT_DIR}/memory/<slug>.md" "${CLAUDE_PROJECT_DIR}/memory/MEMORY.md" \
               "${CLAUDE_PROJECT_DIR}/AGENTS.md"
       git commit -F - <<'EOF'
       docs(memory): <mô tả>
       EOF
       git log --oneline -1

   Phép *Xoá* thì `git rm` file đó — `MEMORY.md` vẫn phải vào **cùng** commit, tách ra là có một
   commit mục lục trỏ vào file không tồn tại. Phép *Không làm gì* thì không có gì để commit.

   Khuôn message và luật **cấm chữ ký AI** nằm ở skill `brain-commit` §3–§4. Đọc ở đó, đừng chép sang
   đây. Bước chọn nhóm file của skill đó **không áp dụng** ở đây: tập file đã biết chính xác là
   các file trên, không có gì để hỏi.

6. **Push ngay sau khi commit — không chờ ai gật.** Chủ brain đã quyết ngày 2026-09-24: memory phải
   lên remote cùng lượt được ghi. Đây là **ngoại lệ hẹp** của `rules` §3, chỉ áp cho
   memory, vì nó vô dụng nếu chỉ nằm ở một máy — máy khác, phiên khác, Codex đều
   lấy tri thức qua `git pull`.

       git push

   Push bị từ chối (remote đã đi trước) thì **`git pull --rebase` rồi push lại**; vẫn hỏng thì
   dừng và báo `[BLOCKED]`, đừng `--force`. Nhánh không có upstream thì
   `git push -u origin <nhánh>`.

   Ngoại lệ này **không nới cho thứ khác**: code, rule, skill vẫn dừng ở commit. Cùng một lượt mà
   cây làm việc còn thay đổi khác thì commit riêng chúng trước, để `git push` không đẩy kèm thứ
   chưa được duyệt.
