---
name: brain-manual-test-rbt
description: Viết test case, kế hoạch regression, hoặc bug report thủ công cho app Shopify theo Risk-Based Testing. Không phải để tự động hoá — script E2E là skill playwright. Use when the user asks to design test cases, a test plan, or write a bug report for manual/regression testing.
---

# Manual test & Test case design (RBT)

MyOwnBrain: 07/12/2026 đổi bố cục ticket sang tickets/<app>/<slug>/ + <worktree>/.run/ (70-decisions/2026-12-07-kho-ticket-tap-trung-trong-brain.md); v2: kết quả chạy ghi vào `.run/test.md`, `test-cases.md` chỉ giữ case.

Cho `qa-lead` chủ trì, `qa-tester` dùng khi task là manual.

## Quy trình
1. **Đọc business intent trước** — PRD, acceptance criteria, cấu hình UI.
   Giao diện là intent; **code có thể đã sai từ trước**. Không lấy hành vi hiện tại làm chuẩn đúng,
   và không đoán expected result.
2. **Phân tích rủi ro (RBT)** — module chạm **tiền, bảo mật, dữ liệu** (billing, `planPrice`,
   dữ liệu chéo shop, phân quyền) là ưu tiên cao nhất, test kỹ nhất.
3. Viết case cover đủ: **happy path + edge + lỗi + biến thể phân quyền/vai trò**.

## Kỹ thuật chọn case
Chọn theo hình dạng của luật, đừng liệt kê theo cảm giác:

| Luật trông như | Kỹ thuật | Case tối thiểu |
|---|---|---|
| Input chia nhóm (loại service, plan) | Phân lớp tương đương | 1 case mỗi nhóm, kể cả nhóm không hợp lệ |
| Có ngưỡng (max 255 ký tự, capacity 3) | Giá trị biên | min · min+1 · max−1 · max · max+1 |
| Kết quả phụ thuộc nhiều điều kiện | Bảng quyết định | 1 case mỗi tổ hợp tạo ra kết quả khác |
| Có trạng thái (pending → confirmed → cancelled) | Chuyển trạng thái | Mọi chuyển hợp lệ + ít nhất 1 chuyển bị cấm |

## Format test case

| ID | Title | Preconditions | Steps | Expected | Priority |

- Test data phải **cụ thể** — `Email: a@b.com`, không viết "email hợp lệ".
- Mỗi case một mục tiêu; steps đánh số; expected **đo được**.
- Case phải để người khác chạy được mà không cần hỏi lại — đó là thước đo chất lượng.

## Coverage bắt buộc cho app Shopify
- **Multi-shop**: data scope theo `shopId` — shop A không thấy được data shop B.
- **Billing/plan**: trial ($0) vs paid · monthly vs yearly · lúc convert giữa các plan.
- **Phân quyền**: super_admin vs user · login-as-shop / login-as-user.
- **Ngữ cảnh chạy**: embedded trong Shopify admin · standalone · widget storefront.

## Regression
Sau mỗi thay đổi, chọn lại tập case chạm **vùng bị ảnh hưởng** — không chạy lại mù cả bộ,
cũng không chỉ chạy đúng case của feature vừa sửa.

Dò vùng ảnh hưởng từ diff, đừng ước lượng:
1. `git fetch` rồi `git diff --name-only origin/master...origin/<nhánh>`, xếp file theo tầng: handler ·
   service · repository · page/component · scripttag · extension.
2. Với mỗi hàm hay hằng bị đổi, grep **nơi gọi nó**. Màn hình và luồng nằm sau những nơi gọi đó là vùng
   phải chạy lại, kể cả màn không nhắc trong ticket. Hằng dùng chung bị đổi nghĩa là ca hay sót nhất.
3. Mỗi case regression ghi thêm **kiểm ở đâu**: UI · Firestore · log · network.

Code chỉ dùng để biết *test ở đâu*. Kỳ vọng vẫn lấy từ doc/brief (`qa-lead`). Cách này lấy ý từ lệnh
`/test-checklist` trong `.claude/commands/` của repo app, nếu repo có lệnh này.

## Audit rủi ro từ đọc code
Khi được giao soi một MR trước khi test, viết thành danh sách `R-n`, đầu file ghi rõ **chưa chạy**. Mỗi
`R-n` gồm: mức độ · đoạn code trích (`path:line`) · tác động lên merchant/khách · câu cần chốt. Sau khi
đo, ghi lại kết quả từng `R-n` (tái hiện được hay không). `R-n` tái hiện được thì chuyển thành `F-n`
trong `test-cases.md` (Run dir `<worktree>/.run/`). Không gọi một `R-n` là bug khi chưa đo.

## Traceability
Map requirement → test case ID, để không sót acceptance criteria nào.

## Ghi kết quả chạy
Chạy xong lượt nào thì ghi kết quả lượt đó ngay, đừng dồn tới cuối bộ. Trong flow, kết quả vào mục `## Check` mới
nhất của `test.md` (Run dir `<worktree>/.run/`), **không** vào `test-cases.md` — mọi dòng mở bằng
`TC-n ·` hay `| TC-n |` trong đó được tính là case. Mỗi case đã chạy có ba thứ:
kết quả (`PASS` / `FAIL` / `Blocked` / `ĐO LẠI` / `GHI NHẬN`, nghĩa ở `qa-tester`) · lượt chạy (ngày, store, **dấu build** đã đọc) · bằng chứng đo được
(id bản ghi, số đơn, giờ VN, chuỗi hiện trên màn). Case chưa chạy thì để trống, không điền phỏng đoán.

## Bug report
Thứ tự cố định, ngắn:
1. Một câu: lỗi là gì.
2. Bước tái hiện đánh số, thao tác trên UI như người dùng thật.
3. Expected (kèm dòng doc trích nguyên văn) vs Actual.
4. Mức nghiêm trọng + **môi trường** (store, dấu build). Thiếu môi trường thì người đọc không tái hiện được.
5. Nguyên nhân trong code, nếu biết: vài dòng, để **cuối cùng**. Mở đầu bằng phân tích code làm người
   đọc không biết phải bấm gì.

Ghi lên tracker (tạo ticket/sub-task, comment, sửa mô tả) là việc ra ngoài: soạn nháp, chờ người giao
duyệt đúng bản nháp đó (`rules` §3). Trước khi soạn, đọc danh sách sub-task sẵn có của ticket cha, vì
người giao hay đã tự tạo trước. Đọc cả comment mới nhất của các bug cùng vùng: fix có thể đã lên rồi
(TICKET-1199 bị nhờ sửa khi đã fix xong, TICKET-1268 tự hết nhờ fix của TICKET-1261).

## An toàn
Test có **ghi/sửa/xoá** dữ liệu: chỉ chạy trên emulator / staging / dev store.
Trên production **chỉ đọc**.
Automation thì kết hợp skill `playwright`.
