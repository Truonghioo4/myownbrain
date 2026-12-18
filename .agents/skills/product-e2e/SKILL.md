---
name: product-e2e
description: Chạy end-to-end toàn bộ pipeline product từ 1 field BRIEF — gộp và gọi nối tiếp 3 skill Step 1 (brief-to-spec) -> Step 2 (taskgraph) -> Step 3 (code). Nhận BRIEF (text ý tưởng/module) + folder đích, tự materialize thành README, sinh PRD/SRS/SPEC, phân rã task-graph.json, rồi orchestrator agent team implement tới lúc bàn giao PR. Chạy auto-sequential, tối thiểu gate, không dừng giữa chừng trừ khi blocker thật. Use when the user says "product-e2e", "chạy e2e", "brief to PR", "từ brief tới code", "end to end pipeline", "gộp 3 step product", hoặc đưa 1 BRIEF + folder cần đi thẳng từ ý tưởng đến implement.
---

# Product E2E — Brief to PR

Skill gộp chạy nối tiếp toàn bộ pipeline product của chủ brain trong 1 lần, từ 1 field BRIEF thô cho tới PR bàn giao:

```
BRIEF (field chủ brain đưa)
  -> Step 1  /product-step1-brief-to-spec   -> PRD + SRS + SPEC
  -> Step 2  /product-step2-taskgraph        -> task-graph.json
  -> Step 3  /product-step3-code             -> implement + PR
```

Mục tiêu: chủ brain chỉ cần đưa BRIEF + folder đích, phần còn lại chạy tự động hết mức có thể, không dừng giữa chừng trừ khi gặp blocker thật (BRIEF quá thiếu, QA fail sau max retry, build vỡ).

## Khi nào dùng

- Có 1 ý tưởng/module mới muốn đi thẳng từ brief đến code, không muốn gọi tay từng step
- Module đủ lớn để xứng đáng cả 3 step (> 5 user stories, > 10 task dự kiến)

Không dùng cho:
- Feature nhỏ (< 3 ngày) — overhead pipeline quá lớn, code thẳng nhanh hơn
- Chỉ muốn tài liệu, chưa muốn implement — gọi `/product-step1-brief-to-spec` riêng
- Đã có sẵn docs — vào thẳng step tương ứng (`/product-step2-taskgraph` hoặc `/product-step3-code`)

## Input

E2E nhận 2 thứ:

1. BRIEF — nội dung ý tưởng/module (bắt buộc). Có thể đưa dưới dạng:
   - Text inline trong lời gọi (chủ brain paste thẳng mô tả)
   - Path tới 1 file `.md` chứa brief
2. FOLDER — folder đích để chứa docs + task-graph (bắt buộc). Ví dụ `projects/my-app/docs/module-X/`.

Nếu chủ brain chỉ đưa BRIEF mà chưa nói folder: hỏi 1 câu folder đích. Nếu chỉ đưa folder mà chưa có BRIEF và folder chưa có README.md: hỏi BRIEF.

## Cấu hình chạy (hỏi 1 lần duy nhất, trước khi bắt đầu)

Để chạy thật sự end-to-end mà không dừng ở giữa, hỏi chủ brain gọn 1 lần rồi apply cho cả pipeline. Dùng AskUserQuestion (tối đa 4 option/câu):

1. Phạm vi phase cho Step 3: `P0` / `P0+P1 (MVP)` / `P0+P1+P2` / `All (P0->P3)` — default `P0+P1 (MVP)`
2. Model: `All Opus` / `Mixed (Opus + Sonnet cho test/CRUD)` — default `Mixed`
3. Review gate tài liệu (Step 1): `Auto (không dừng review PRD/SRS/SPEC)` / `Dừng review sau mỗi doc` — default `Auto`

Lưu lựa chọn thành `E2E_CONFIG`. Nếu chủ brain không trả lời / bảo "cứ chạy": dùng toàn bộ default (MVP, Mixed, Auto).

## Quy trình

### Bước 0 — Chuẩn bị folder + README từ BRIEF

1. Tạo FOLDER nếu chưa tồn tại.
2. Materialize BRIEF thành `{FOLDER}/README.md`:
   - Nếu BRIEF là path file: copy nội dung vào README.md
   - Nếu BRIEF là text inline: ghi thẳng vào README.md
   - Nếu FOLDER đã có README.md và chủ brain không đưa BRIEF mới: dùng README.md hiện có
3. Pre-check nhanh chất lượng BRIEF theo checklist Step 1 (Problem, Users, Scope, Core features, Success criteria, Constraints, Context — cần >= 5/7). Nếu thiếu > 2 mục: DỪNG 1 lần, liệt kê mục thiếu, hỏi chủ brain bổ sung rồi tiếp (không đoán bừa cho module lớn).

### Bước 1 — Chạy Step 1: brief-to-spec

Invoke skill `product-step1-brief-to-spec` với FOLDER vừa chuẩn bị.

- Chạy full: README validation -> codebase scan -> PRD -> SRS -> SPEC, kèm quality gate mỗi bước.
- Review gate: theo `E2E_CONFIG.review`. Nếu `Auto` -> KHÔNG dừng review, tiếp luôn sau mỗi doc (chỉ vẫn chạy quality gate tự động). Nếu `Dừng` -> để chủ brain review từng doc như bình thường.
- Sau khi xong: verify đủ 3 file `PRD.md`, `SRS.md`, `SPEC.md` trong FOLDER. Thiếu file nào -> retry step tương ứng 1 lần, vẫn thiếu -> escalate chủ brain.

### Bước 2 — Chạy Step 2: taskgraph

Invoke skill `product-step2-taskgraph` với cùng FOLDER.

- Sinh `{FOLDER}/task-graph.json` từ SPEC + SRS.
- Validation tự động: JSON hợp lệ, không circular dependency, FR coverage đầy đủ.
- Sau khi xong: verify `task-graph.json` tồn tại + parse được + có `tasks[]` không rỗng. Fail -> retry 1 lần -> escalate.

### Bước 3 — Chạy Step 3: code

Invoke skill `product-step3-code` với cùng FOLDER.

- Precondition check tự pass (5 file đã đủ do Step 1+2 sinh ra).
- Apply `E2E_CONFIG` vào 5 câu setup của Step 3 thay vì hỏi lại chủ brain:
  - Model per agent: theo `E2E_CONFIG.model`
  - Execution mode: `auto-sequential`
  - Phase filter: theo `E2E_CONFIG.phases`
  - Max retry: 3, on_max_retry: `escalate`
  - Parallel: có, max_parallel: 3
- Chạy tới hết phase đã chọn: implement + QA + build check + integration test + review per phase.
- Kết thúc: sinh PR description, tạo branch + push + `gh pr create` nếu có remote; nếu không -> in PR description cho chủ brain.

### Bước 4 — Summary end-to-end

In tóm tắt toàn pipeline:

```
Product E2E hoàn tất — {module-name}

Step 1 (brief-to-spec):
- PRD {KB}, SRS {KB} ({N} FR), SPEC {KB} ({M} endpoints)
Step 2 (taskgraph):
- {total} tasks (P0={n}, P1={n}, P2={n}, P3={n}), {hours}h estimate, {coverage}% FR
Step 3 (code):
- {completed}/{target} task done, build {pass/fail}, tests {pass/total}
- Spec issues: {count}
- PR: {url hoặc "in ra để chủ brain push"}

Folder: {FOLDER}
```

## Thực thi

- Gọi 3 skill TUẦN TỰ, mỗi skill nhận cùng 1 FOLDER. Không parallel giữa các step (mỗi step phụ thuộc output step trước).
- Chỉ dừng (escalate) khi: BRIEF thiếu > 2 mục checklist, 1 step fail sau retry, hoặc Step 3 escalate theo rule của nó (QA fail max retry, build vỡ, migration risk cao...).
- Ở chế độ `Auto`, KHÔNG hỏi chủ brain giữa các step — chạy thẳng Step 1 -> 2 -> 3. Hỏi duy nhất 1 lần ở đầu (cấu hình) + 1 lần nếu BRIEF quá thiếu.
- Nếu session gián đoạn: mỗi step tự resume được (Step 1 partial run, Step 3 có task-status.json). Invoke lại `/product-e2e {FOLDER}` -> detect step nào đã xong (có PRD/SRS/SPEC? có task-graph.json? có .product-dev-team/task-status.json?) -> tiếp từ step chưa hoàn tất.

## Ghi chú

- E2E chỉ là lớp orchestration mỏng gọi 3 skill có sẵn — mọi logic chi tiết (quality gate, agent brief, parallel, review) nằm trong từng skill con.
- Estimate thời gian (AI agent wall-clock, không phải human): module medium ~ 2-5 giờ end-to-end tuỳ số task; module lớn (>150 task) có thể 4-10 giờ. Token cost tương ứng heavy task ($10-100).
- Muốn kiểm soát kỹ từng bước -> gọi tay `/product-step1-brief-to-spec` -> `/product-step2-taskgraph` -> `/product-step3-code`. E2E dành cho lúc đã tin pipeline và muốn chạy 1 phát.
