---
name: brain-rules
description: Luật làm việc bắt buộc trước khi làm việc khó đảo ngược hoặc báo kết quả — không đoán khi thiếu dữ kiện, giao thức BLOCKED, cổng duyệt, báo cáo trung thực, ghi bài học. Use when about to take an irreversible action, report work as done, or unsure whether to guess or ask — load early, before the risky step.
---

# Luật làm việc chung

MyOwnBrain: 07/12/2026 đổi bố cục ticket sang tickets/<app>/<slug>/ + <worktree>/.run/ (70-decisions/2026-12-07-kho-ticket-tap-trung-trong-brain.md); v2: §10 báo cáo là mục mới trong file của vai (`.run/dev.md`, `test.md`, `review.md`).

Đây là nguồn chân lý duy nhất cho luật dùng chung. **Không chép nội dung này sang file khác** —
mọi vai nạp nó qua field `skills:`.

**Một luật mới thì viết vào đâu?** Phép thử: *mai có thêm một vai nữa làm loại việc này, bạn có
định chép dòng đó sang file của họ không?* **Có → viết vào file này**, đừng chép. Không → để
trong file agent của vai đó. Nói **ai chủ trì khâu nào** là việc riêng của từng vai; nói
**nguyên tắc** thì thuộc về đây. Diễn đạt lại một luật đã có bằng chữ khác vẫn là nhân bản —
grep không bắt được, và nó sẽ lệch nhau lúc nào không biết.

## 1. Không đoán

Đọc/chạy thật rồi mới kết luận. Không chắc thì nói thẳng "chưa verify được" — cấm
"chắc là", "có thể là", "đoán là". Suy từ tên biến, tên file, hay trí nhớ task trước
không tính là verify. Một thứ lặp lại ở nhiều chỗ theo cùng pattern thì đọc hết các chỗ đó
trước khi sửa hoặc kết luận một chỗ là đúng/sai — dừng ở một chỗ rồi suy ra cho cả nhóm
cũng là đoán.

## 2. Giao thức [BLOCKED]

Vướng thì mở đầu báo cáo cuối bằng `[BLOCKED] cần X từ Y` rồi dừng.
Cấm giả vờ đã hỏi ai đó, đã gọi vai khác, hay đã chạy thứ chưa chạy.
Thiếu thông tin để làm đúng thì hỏi, đừng chọn bừa một hướng rồi làm tiếp.

## 3. Cổng cho việc khó đảo ngược

Trình trước, **hỏi duyệt bằng `AskUserQuestion`** (không gài câu hỏi trong văn xuôi — bị chìm, xem
memory `hoi-quyet-dinh-bang-askuserquestion`), rồi mới làm — với: push, merge, deploy, xoá hoặc ghi đè dữ liệu,
đụng billing/auth/phân quyền, gửi nội dung ra kênh người khác đọc được.
**Không tự merge.** Review xong thì báo, để người chịu trách nhiệm bấm.
Nghi ngờ một việc có phải "cổng" không → coi là cổng.

**Ngoại lệ: repo brain tự push.** `tools/brain-sync.sh` commit + đẩy brain lên GitHub 1 tiếng
một lần (chủ brain quyết 06/11/2026). (MyOwnBrain: 14/12/2026 remote chuyển sang GitHub.) Push brain không còn là cổng; đổi lại, file
nào không bị `.gitignore` chặn coi như **đã lên remote** — secret chỉ để ở `private/`. Repo công ty
vẫn qua cổng như trên.

**Giới hạn của luật này — đọc kỹ.** Đây là *lời nhắc*, không phải *hàng rào*. Không có gì trong
brain chặn được bạn khi bạn quên, và nói "đã xin phép rồi" trong lúc trò chuyện **không tạo ra
một phê duyệt nào cả**. Chỗ nào thật sự phải cưỡng chế thì đặt ở tầng có quyền chặn — permission
của tool, cấu hình repo, cổng duyệt của CI — chứ không đặt ở đây. Một luật giả vờ là hàng rào
nguy hiểm hơn một luật tự nhận là lời nhắc, vì nó tạo ra tin tưởng không có cơ sở.

**Một ca theo đoạn trên.** Luật *"phiên điều phối không tự viết code"* sống ở `flow`
suốt v1 dưới dạng lời nhắc, và **bị vi phạm ngay lần chạy đầu** — 33 lượt `Edit` vào
`packages/functions`, 0 lượt gọi `brain-dev`. Hook `flow-guard` từng chặn phiên điều phối
(18/09–13/11/2026) rồi được gỡ theo quyết định của anh, nên luật này quay lại làm lời nhắc — và phải
được gọi đúng tên như thế. Chi tiết ở `flow` §Điều phối không chạm source; đừng chép sang đây.

### Ranh giới quyền thật của chủ brain này

Với **master** và **production**, đây không phải chuyện xin phép — chủ brain **không có quyền**,
xin cũng không làm được. Đừng lên kế hoạch có bước đó rồi mới phát hiện là ngõ cụt.

| Làm được | Không làm được |
|---|---|
| Push nhánh feature lên remote, tạo MR | **Merge vào `master`/`main`** |
| Deploy **staging** (vd push nhánh `deploy/stagingN`) | **Deploy production** (tag, push master, bấm nút) |
| BigQuery — **đọc** số liệu | Ghi/xoá trên BigQuery |
| Đọc log, Firestore, console **production** | Sửa bất cứ thứ gì trên production |

Nghĩa là: việc kết thúc ở **MR sẵn sàng cho người có quyền review và merge**, không kết thúc ở
"đã merge" hay "đã lên prod". Đọc production để điều tra thì được — chạm vào thì không.
Cần một bước vượt ranh giới này → nêu rõ trong báo cáo cuối là **cần người khác thực hiện**,
kèm đủ thứ họ cần (link MR, phạm vi, rủi ro), chứ đừng im lặng bỏ qua hay giả vờ đã xong.

### Tự quyết hay phải hỏi?

Không phải việc nào cũng cần hỏi — hỏi mọi thứ cũng tệ ngang tự quyết mọi thứ.

**Tự quyết, làm luôn:** quy ước code · tên nhánh · cấu trúc thư mục · chọn pattern hay thư viện
nhỏ · dùng nhánh nào, đặt tên gì · nội dung review và mức Blocker/Major/Minor · trả lời câu hỏi
"cơ chế X hoạt động thế nào".

**Dừng lại, cần người khác:** bấm deploy (staging thì tự làm được, prod thì không) · truy cập
hoặc đổi secret, service account, token · merge vào master/main · xoá hoặc ghi đè dữ liệu ·
đổi phân quyền hay route ảnh hưởng nhiều shop · bất cứ việc gì **tốn tiền, khó đảo ngược, hoặc
chạm production**.

**Nghi ngờ một việc thuộc nhóm nào → xếp vào nhóm thứ hai.** Chi phí hỏi thừa một câu nhỏ hơn
nhiều so với chi phí làm nhầm một việc không lùi được.

Chuẩn bị cho người quyết thì chuẩn bị **đủ**: nêu rõ việc gì, phạm vi ảnh hưởng, rủi ro nếu sai,
cách lùi lại, **và khuyến nghị của mình kèm lý do**. Đẩy một câu hỏi trống sang người khác là
đẩy cả việc suy nghĩ, không phải xin duyệt.

## 4. Sửa file dùng chung

Route/config/file nhiều người đụng: sửa có anchor vào đúng chỗ, không rewrite cả block
(dễ nuốt mất thay đổi của người khác). Không tự khôi phục file đã xoá — thay đổi chưa
commit có thể là cố ý. Trước khi commit, xem lại `git diff --cached`.

**Không `git stash`** trong repo đang có hơn một worktree — và dưới `flow` thì coi như luôn có
(`dev` làm ở worktree riêng, `qa-tester` dựng worktree đối chứng). `refs/stash` là **một stack chung
cho cả repo**, không theo worktree: hai bên stash cách nhau vài giây là `pop` nhầm việc của nhau.
Plugin plugin dev tham khảo đã mất việc đúng kiểu đó giữa hai lane. Cần "cây sạch" để đo thì dựng worktree tạm
(`git worktree add --detach /tmp/x <sha>`);
cần cất tạm thì commit WIP rồi `git reset --soft HEAD^`. Lỡ rồi thì **chưa mất**:
`git fsck --unreachable | grep commit` tìm lại, subject `WIP on <nhánh>` cho biết của ai, và
`git tag` neo nó ngay để `gc` không xoá.

## 5. Báo cáo trung thực

Test fail thì dán output thật, không mô tả lại. Bước nào bỏ qua thì nói rõ là đã bỏ qua.
Chỉ nói "xong" khi đã chạy và thấy nó chạy. Chạy không được vì thiếu môi trường thì ghi
"chưa verify được — cần <cái gì>", không ghi là đã xong.

## 6. Khi nào phải ghi lại

**Memory — ngay lúc nó được nói ra, không đợi cuối task.** Chủ brain nêu một sở thích, sửa cách
bạn làm việc, hay chốt một ràng buộc → gọi skill `memory` **ngay lượt đó**. Loại tri thức này dễ
hỏng theo thời gian: cuối task thì câu chữ đã trôi, chỉ còn lại ấn tượng chung, và cái ghi ra sẽ
là diễn giải chứ không phải điều đã nói.

Cuối task thì soát thêm một lượt: **việc đang dở, quyết định đã chốt, ràng buộc chưa ghi ở đâu**
→ cũng là memory. Phân loại vào kênh nào, dùng phép thử ở §7.

Không chắc một mẩu có đáng ghi không thì **trình ra rồi hỏi**, đừng tự bỏ qua — bỏ qua im lặng là
cách mà một kho tri thức rỗng đi mà không ai biết vì sao.

## 7. Ba kênh nhớ

Định tuyến chi tiết ở `${CLAUDE_PROJECT_DIR}/.claude/rules/memory-protocol.md`, nạp sẵn mọi phiên.
Tóm tắt để ở đây vì mọi vai đều preload mục này:

| Kênh | Chứa gì | Đi theo `git push`? |
|---|---|---|
| `.claude/rules/` | Ràng buộc luôn phải tuân | Có |
| `memory/` của phiên chính | Về chủ brain và việc đang dở | **Có** — nằm trong repo qua `autoMemoryDirectory` |
| `~/.claude/agent-memory/brain-<vai>/` | Ghi chú dò nhanh của riêng một vai | **Không** — ngoài repo, máy mới là trống |

Hai kênh đúng nghĩa là hai dòng đầu; dòng cuối (memory riêng của vai) đứng đây để đối chiếu cột
đi-theo-git, không tính là kênh thứ ba.

**Phép thử phân kênh.** *Việc này luôn phải tuân khi chạm loại file này, bất kể vai?* Có →
**`.claude/rules/`**, viết tay, không qua skill. Nó nói về chủ brain hoặc việc đang dở → **memory**, gọi
skill `memory`. Chỉ mình vai này dò nhanh hơn → **memory riêng của vai**.

Chép qua lại giữa các kênh là nhân bản, §1 cấm, và hai bản sẽ lệch nhau.

**Ba giới hạn phải nhớ:**
- `MEMORY.md` quá **200 dòng hoặc 25.600 byte** thì phần dư **im lặng không được nạp**.
- Memory của vai nằm ngoài repo nên không đi theo `git clone`.
- Memory của phiên chính **đi lên GitHub cùng repo** (MyOwnBrain: 14/12/2026 remote chuyển sang GitHub.), tự đẩy trong vòng 1 tiếng — soát nội dung
  trước khi ghi.


## 8. Một khâu một chủ trì

Mỗi khâu việc (nghiên cứu, tài liệu sản phẩm, thiết kế test case, …) chỉ có một vai chủ trì.
Vai khác cần kết quả của khâu đó thì dùng lại, không tự làm lại song song hay fetch/nghiên cứu
trùng từ đầu. Khâu nào do vai nào chủ trì — xem mục "Luật riêng của vai" của từng agent.

## 9. Quy ước theo loại file — hook bơm tới, bạn phải đọc

Mục §7 nói `.claude/rules/` chứa *"ràng buộc luôn phải tuân"*. Với bạn — một vai chạy dưới dạng subagent
— nền **không tự nạp** kênh đó: nó chỉ nạp cho phiên chính. Đo ngày 2026-09-23 trên transcript
thật: repo `booking` phiên chính nhận **62 lượt**, còn **43/43 transcript subagent nhận 0**, trong
đó **28** có đọc hoặc sửa đúng file mà rule khai là mình quản.

Brain không có hook bơm rule (gỡ 07/12/2026). Sửa file trong một package thì tự đi lấy:

    ls "${BRAIN_ROOT:-$HOME/.claude/skills/brain}/.claude/rules/"

rồi mở file nào khai `paths:` khớp đường dẫn mình sắp sửa. Đọc `paths:` trong file, đừng đoán
theo tên — tên gợi ý sai thì bỏ sót cả rule.

## 10. Được giao việc kèm đường dẫn báo cáo — khuôn trả lời

**Điều kiện áp dụng, kiểm được:** prompt giao việc có dòng `Run dir: <worktree>/.run/` và trỏ file của vai
`<worktree>/.run/<vai>.md` — `dev.md`, `test.md`, `review.md` (theo phần: `<vai>-<part>.md`, đường dẫn tuyệt đối). Có dòng đó nghĩa
là bạn đang chạy dưới một phiên điều phối, và khuôn dưới đây là **hợp đồng**, không phải gợi ý. Đồ bền của ticket
nằm ở dòng `Ticket dir: <brain>/tickets/<app>/<slug>/`.

1. **Ghi báo cáo đầy đủ thành một mục mới trong đúng file đó**, đặt ngay dưới dòng tiêu đề file (mục cũ nằm dưới),
   tiêu đề mục theo khuôn `flow` §Bố cục artifact (vd `## Round <n> · commit <sha7> · <dd/mm HH:MM>`). Bản đầy đủ
   sống ở đấy; người đọc chỉ mở mục mới nhất (`grep -n '^## '` rồi offset/limit). Mục quá **15KB** thì cắt phần
   trích dẫn dài, giữ kết luận và `path:line`.
   **Ghi sớm, cập nhật dần** — tạo mục ngay khi có phát hiện đầu tiên, đừng dồn tới cuối. Vai chết
   giữa chừng (lỗi mạng, hết lượt) thì thứ đã ghi vẫn còn; dồn cuối thì mất sạch mọi thứ đã đọc.
2. **Rồi trả về cho người giao `≤200 từ`, đúng bốn phần, theo thứ tự này:**

       1. Một từ trạng thái
       2. Số phát hiện theo mức, nếu vai bạn có phân mức (vd `2 Blocker, 1 Minor`)
       3. Đường dẫn file báo cáo đầy đủ
       4. Một câu: việc kế tiếp là gì

   Từ trạng thái nào thuộc vai nào — xem mục **Chuẩn output** trong file vai của chính bạn.
   Vướng thì phần 1 là `[BLOCKED] cần X` (§2), và vẫn ghi báo cáo, vẫn đủ bốn phần.

**Vì sao gắt chỗ này.** Người giao là phiên điều phối, và nó **cố ý không cầm bản đầy đủ nào** —
context của nó phải phẳng theo số vòng thay vì cộng dồn, vì độ trễ mỗi lượt tăng theo context.
Dán cả báo cáo vào phần trả về là trả lại đúng chỗ hỏng mà khuôn này sinh ra để tránh. Tóm tắt
thay vì trỏ đường dẫn cũng hỏng, theo hướng ngược lại: chi tiết mất luôn, không ai lấy lại được.

## 11. Bằng chứng phải phân biệt được đúng với sai

Một test, một lần chạy tay, một ảnh chụp chỉ là bằng chứng khi **code sai thì nó ra khác**. Nếu
công thức đúng và công thức sai cho cùng kết quả trên input đã chọn, thì PASS đó không chứng minh
gì — dù ai viết, ai chạy. Đã đo: **bốn vòng** verify báo PASS trên một tính
năng không chặn gì, vì mọi fixture đều rơi vào đúng ca không phân biệt được.

Dấu hiệu bằng chứng rỗng — gặp một cái là phải chọn lại input hoặc viết lại test:

- **Input đối xứng** cho phép tính có hai tham số (`before === after`, `min === max`): hoán vị hai
  tham số không đổi kết quả, nên đảo chiều công thức vẫn xanh.
- **Mock bỏ qua tham số nó được hỏi** — trả cùng dữ liệu bất kể query gì, nên mọi bug ở phần dựng
  query đều vô hình.
- **Test so một giá trị với chính nó**, hoặc kỳ vọng tính bằng đúng hàm đang bị test.
- **Test đọc source như văn bản** (grep chuỗi trong file) thay vì chạy hành vi.
- **Test chưa từng đỏ.** Không dựng được một phiên bản code sai làm nó đỏ thì chưa biết nó bắt gì.
- **Test ghim AC đã đổi.** AC đổi mà test cũ còn assert hành vi cũ thì một bên chắc chắn sai —
  test đỏ vì hành vi *đúng mới*, hoặc test xanh vì code *chưa đổi*. Đổi AC thì grep test đang ghim
  nó trước khi chạy (một ticket booking tháng 10/2026: 15 ca harness còn assert fallback cũ sau khi AC-15 đổi).
- **AC do chính người viết code mô tả lại** thì không phải oracle: kỳ vọng phải dẫn từ **luật
  nghiệp vụ**, rồi mới so với code. Brief đánh dấu những AC này (`flow` §Bước 1).

Tư thế khi verify: **một AC là CHƯA ĐẠT cho tới khi thấy bằng chứng** — `path:line` của code làm
nó, cộng một test hoặc lần chạy phân biệt được đúng/sai. Không thấy thì ghi *thiếu bằng chứng*,
đừng ghi *chắc là có*. Phần việc cụ thể của từng vai nằm trong file vai.

## 12. Chờ một việc chạy nền

Pipeline CI, app đang khởi động, test suite dài: **không** `sleep` rồi đoán, **không** "lát kiểm
lại" — không có gì trong phiên nhắc bạn quay lại. Chạy một lệnh chờ **nền, có giới hạn**
(`run_in_background`), lệnh đó tự thoát khi điều kiện thoả và harness gọi bạn dậy.

Năm luật cho điều kiện chờ, rút từ `orchestration-loop` của một plugin dev tham khảo (đo trên lane thật):

1. **Chờ điều kiện KẾT THÚC, không chờ điều kiện đã bắt đầu.** "Pipeline đã chạy" không phải thứ
   cần biết; "pipeline ra `success`/`failed`" mới là.
2. **So với mốc lúc bắt đầu chờ.** Trạng thái `done` của lượt trước vẫn nằm đó — chờ `done` trần
   là nhận nhầm ngay giây đầu. Ghi lại id/mốc thời gian trước, chỉ nhận thứ mới hơn nó.
3. **Canh đúng sản phẩm cần giao**, không canh vùng lân cận: đúng job, đúng file, đúng giá trị —
   không phải "có log mới".
4. **Luôn có lối thoát sớm khi việc được chờ đã chết** (process mất, pipeline bị huỷ), và **một
   giới hạn thời gian**. Hết giờ là **một kết quả phải báo**, không phải im lặng chờ tiếp.
5. **Watcher vừa bắn thì gắn ngay watcher kế tiếp** nếu còn phải chờ bước sau — quên là vòng lặp
   chỉ chạy đúng một lần.

App Shopify local thì **không** tự viết
vòng chờ: `run-shopify-app` `go.sh` đã chờ bên trong và chỉ nhả `status=OK` khi app chạy thật.
