---
name: brain-fix
description: Quy trình sửa bug nhiều vai — xác minh bug có thật, điều tra gốc rễ trước khi sửa, rồi chạy tiếp bằng máy của skill flow. Gọi cả dàn vai nên khi tự triệu tập phải xin gật trước. Vietnamese triggers - sửa bug, fix lỗi, bug BOOK-xxx, chỗ này lỗi, không chạy đúng. Use when the user reports a bug and wants it fixed through the multi-role brain workflow.
argument-hint: [mã ticket hoặc mô tả bug]
---

# Quy trình sửa bug

MyOwnBrain: 07/12/2026 đổi bố cục ticket sang tickets/<app>/<slug>/ + <worktree>/.run/ (70-decisions/2026-12-07-kho-ticket-tap-trung-trong-brain.md); v2: xác minh, gốc rễ, báo cáo vòng thành mục trong `.run/test.md` / `.run/dev.md`.

```
bug được báo
  A  XÁC MINH   qa-tester — bug có thật không?      ← cổng rẻ nhất
       ├ NOT_REPRODUCIBLE  → DỪNG, hỏi người báo
       ├ WORKS_AS_DESIGNED → DỪNG, đây là feature → /brain-flow
       └ CONFIRMED         → tiếp
  B  GỐC RỄ     dev điều tra, CẤM sửa                ← cổng 2
  →  BRIEF.md  →  1b TESTCASE qa-lead (TC-1 = bước tái hiện ở A, mỗi chỗ cùng pattern ≥1 TC)
  →  từ đây chạy BẰNG MÁY CỦA `flow`: bước 3 BUILD → 4 VERIFY → 5 LOOP → 6 HANDOFF
```

**Skill này chỉ có hai bước riêng.** Mọi thứ còn lại — triage, hai luật bàn giao, bố cục artifact,
vòng lặp và guard, tầng cưỡng chế, luật xuyên suốt — **đọc thẳng ở
`${CLAUDE_PROJECT_DIR}/.claude/skills/brain-flow/SKILL.md`**. Không chép sang đây: `rules` §1 cấm nhân bản, và
hai bản sẽ lệch nhau.

Chế độ áp từ `flow` §Chế độ; fix luôn là `BUILD`.

Bố cục artifact và marker giống hệt `flow` §Bước 0 và §Bố cục artifact: worktree dựng ngay khi nhận bug, kể cả
lúc mới xác minh · marker `docs/plans/.flow-active` (worktree) · Ticket dir `<ART>` =
`${CLAUDE_PROJECT_DIR}/tickets/<app>/<slug>/` (`BRIEF.md`, `VERIFY.md`; `README.md` chỉ khi đường ≥ M) · Run dir
`<RUN>` = `<worktree>/.run/` (`test.md` mục `## Verify bug`, `dev.md` mục `## Root cause`, các mục vòng).
**Bật cổng trước khi chạy bước A** — nhưng ai được
bật thì theo `flow` §Cổng bật và vòng đời marker: gõ tay lệnh thì chạy thẳng, **model tự triệu tập
skill này thì phải xin gật trước**, chưa gật thì chưa ghi marker và chưa gọi vai nào.

```
# Đã dựng worktree, <ART>, <RUN>, dòng INDEX.md (README.md khi đường ≥ M) theo flow Bước 0 §Rồi dựng chỗ làm. Rồi:
cd <worktree>
mkdir -p docs/plans
printf '%s\n%s\n' '<TICKET>' "$ART" > docs/plans/.flow-active
```

Hai nhánh `DỪNG` ở bước A **không đi qua bước 6 của `flow`**, nên phải **tự xoá marker**, ghi `VERIFY.md`
và đổi `status: on-hold` (ở `INDEX.md`, và `README.md` nếu có) trước khi dừng — cùng mục đó liệt kê đủ mọi lối ra.

---

## Bước A — `brain-qa-tester`: bug này có thật không?

Giao tester chứ không giao dev: đây là khâu verify, và dev vào từ đầu thì nó bắt đầu sửa mất.

Đưa **nguyên văn** mô tả bug (đây là ngoại lệ hợp lệ của luật "trỏ đường dẫn" — lúc này chưa có
`BRIEF.md` nào để trỏ). Yêu cầu tái hiện đúng các bước được mô tả, ghi
mục `## Verify bug · <kết quả>` lên đầu `<RUN>/test.md`, và mở đầu tóm tắt bằng đúng một trong ba từ:

| Kết quả | Nghĩa | Điều phối làm gì |
|---|---|---|
| `CONFIRMED` | Tái hiện được, có bằng chứng thật | Sang bước B |
| `NOT_REPRODUCIBLE` | Làm đúng các bước mà không ra lỗi | **DỪNG.** Báo người giao: đã thử gì, thiếu gì (môi trường, tài khoản, dữ liệu, phiên bản) |
| `WORKS_AS_DESIGNED` | Tái hiện được nhưng hành vi đó đúng thiết kế | **DỪNG.** Đây là yêu cầu đổi hành vi, không phải bug → `/brain-flow` |

Thiếu bước tái hiện tới mức không thử được → `[BLOCKED] cần X`. Dừng, hỏi người báo. **Không đoán
bước tái hiện.**

**Chế độ verify của `flow` bước 0 KHÔNG áp cho bước này.** Chủ brain có chọn `KHÔNG APP THẬT` thì
xác minh một bug vẫn phải **tái hiện thật** — bằng test tự động thì tốt, không nổi thì
`[BLOCKED] cần X` rồi hỏi người báo. Cắt bước tái hiện để đi nhanh là mở đường cho cả ca fix sửa
một thứ chưa chắc hỏng, đúng thứ cổng này sinh ra để chặn. Chế độ chỉ bắt đầu có hiệu lực từ
bước 4 của `flow` trở đi.

Đây là cổng rẻ nhất trong cả quy trình: tốn một lượt tester để khỏi tốn cả buổi dev sửa một thứ
không hỏng.

## Bước B — `brain-dev`: điều tra gốc rễ, **không sửa**

Đưa: mô tả bug · đường dẫn `<RUN>/test.md` (mục `## Verify bug`). Yêu cầu **báo cáo điều tra, cấm sửa dòng nào**,
ghi vào mục `## Root cause` của `<RUN>/dev.md`:

1. **Gốc rễ**: `path:line` gây lỗi và **cơ chế** — vì sao dòng đó dẫn tới triệu chứng kia.
2. **Mọi chỗ khác cùng pattern**: grep hết rồi liệt kê. Vá một chỗ bỏ sót ba chỗ là cách hỏng phổ
   biến nhất ở repo nhiều controller giống nhau (`rules` §1).
3. **Hướng sửa đề xuất** + rủi ro + phạm vi ảnh hưởng.

Tách khâu này khỏi việc sửa là để dev phải trình giả thuyết **trước khi** được sửa theo nó. Sửa
xong rồi mới giải thích thì lời giải thích luôn khớp với thứ vừa sửa.

Điều phối đọc tóm tắt rồi quyết:

- Gốc rễ ghi kiểu **"có thể do…", "chắc là…"** → trả lại, yêu cầu verify thật. `rules` §1 cấm đoán.
- Gốc rễ chạm **schema, dependency, billing/auth, xoá data** → `rules` §3, dừng hỏi người quyết
  trước khi sửa.
- Gốc rễ rõ → sang bước tiếp.

## Chuyển sang máy của `flow`

Điều phối gộp kết quả hai bước trên thành `<ART>/BRIEF.md` — đủ sáu mục như `flow`
bước 1, trong đó:

- mục **Yêu cầu** = mô tả bug + expected/actual,
- mục **Acceptance criteria** = bug cũ hết **và** các chỗ cùng pattern ở `## Root cause` §2 đã xử,
- mục **Ràng buộc** = trỏ `<RUN>/dev.md` mục `## Root cause`, **và chép nguyên hai câu hỏi ở cuối file này vào đó**.

**Bắt buộc ở BUILD: test tái hiện bug viết TRƯỚC khi sửa.** Bắt nó **đỏ vì đúng bug đó** — chạy và
dán output đỏ — rồi mới fix cho nó xanh. Fix xong mới viết test thì test chỉ chứng minh code hiện
tại chạy được, không chứng minh bug từng tồn tại, cũng không canh được lần tái phát sau;
đó là "xanh giả". Không tái hiện nổi bằng test tự động (cần dev
store, cần dữ liệu thật) → ghi rõ **vì sao** trong mục `## Round` của `<RUN>/dev.md` và tái hiện tay kèm bằng chứng,
đừng bỏ qua im lặng.

**Rồi chạy `flow` bước 1b — test case — trước BUILD.** Prompt `qa-lead` trỏ thêm `<RUN>/test.md` mục `## Verify bug`
và `<RUN>/dev.md` mục `## Root cause`, kèm hai yêu cầu riêng của ca bug:

- `TC-1` = **đúng các bước tái hiện ở mục `## Verify bug`**, kỳ vọng = expected của bug. Đây là case hồi
  quy, test đỏ của BUILD phải bám nó.
- Mỗi chỗ cùng pattern ở `## Root cause` §2 có **ít nhất một `TC`** — sót chỗ nào thì câu hỏi 2 cuối
  file này không có gì để chấm.

Rồi chạy tiếp **`flow` bước 3 → 6**, không đổi gì. Bug hầu như luôn đi đường **M**; chỉ lên **L**
khi gốc rễ chạm schema/auth/billing/nhiều shop.

**Chốt chế độ verify ở đúng đây, không chốt sớm hơn.** Hỏi `AskUserQuestion` — `APP THẬT` hay
`KHÔNG APP THẬT` (`flow` §Trục thứ hai) — rồi ghi vào `README.md` cùng đường triage (đường XS: `<RUN>/log.md`). Hỏi từ đầu ca
là hỏi thừa: bước A có thể trả `NOT_REPRODUCIBLE` hay `WORKS_AS_DESIGNED` và kết thúc cả ca, lúc
đó câu vừa hỏi chẳng dùng vào đâu. Đây là ngoại lệ có lý do của luật "hỏi một lần, hỏi hết" —
luật đó chống **hỏi lắt nhắt**, không chống **hỏi đúng lúc câu trả lời bắt đầu có ích**.

## Hai câu hỏi riêng của ca bug — chép vào `BRIEF.md` §Ràng buộc

1. **Fix có đúng gốc rễ không, hay vá triệu chứng?** Che triệu chứng thì bug quay lại ở chỗ khác,
   khó hơn.
2. **Các chỗ cùng pattern liệt kê ở `dev.md` mục `## Root cause` §2 đã sửa hết chưa?** Sót chỗ nào là `Blocker`.

**Phải nằm trong `BRIEF.md`, không được để nằm mỗi ở đây.** `reviewer` không đọc file skill này,
và prompt giao vai chỉ có 5 dòng trỏ đường dẫn (`flow` §Hai luật bàn giao) — không có khe nào chở
hai câu này sang. `BRIEF.md` là thứ duy nhất mọi vai chắc chắn mở ra. Không cắm vào đó thì hai câu
rơi im lặng, và bước 4 của một ca bug chạy y hệt bước 4 của một ca feature — tức là mất đúng phần
khiến `fix` khác `flow`.
