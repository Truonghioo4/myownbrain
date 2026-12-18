---
name: product-step3-code
description: Orchestrator agent team đọc PRD/SRS/SPEC/task-graph.json của 1 module và tự động implement toàn bộ đến khi bàn giao PR. Hỗ trợ multi-agent (Orchestrator + Backend + Frontend + Migration + Test + QA + Review), mỗi agent chọn được model riêng, chạy auto-sequential hoặc step-by-step per phase. Parallel execution cho independent tasks. Build check + integration test giữa chừng. Dùng cho mọi project có đủ docs pipeline. Use when user says "product-step3-code", "chạy dev team", "implement module X", "bắt đầu code module", hoặc đưa path tới folder docs có task-graph.json.
---

# Product Dev Team -- Orchestrator

Skill điều phối một đội agent chuyên môn (backend, frontend, migration, test, QA, review) để tự động implement một module end-to-end từ bộ tài liệu đặc tả (PRD + SRS + SPEC + task-graph.json) cho tới lúc hoàn thành PR bàn giao.

Skill này generic -- dùng được cho bất kỳ project nào miễn là module có đủ bộ docs pipeline theo chuẩn `product-step1-brief-to-spec`.

Pipeline đầy đủ: Step 1 (brief-to-spec) -> Step 2 (taskgraph) -> Step 3 (code, skill này).

## Khi nào dùng

Tiên quyết (PHẢI có đủ, nếu thiếu file nào thì dừng + suggest skill phù hợp):

- `README.md` -- brief ngắn về module
- `PRD.md` -- Product Requirements Document
- `SRS.md` -- Software Requirements Specification (IEEE 830), FR có Given-When-Then AC
- `SPEC.md` -- Technical Specification chi tiết (data model, API, service)
- `task-graph.json` -- đồ thị task đã phân rã (output của `/product-step2-taskgraph`)
- `TEST-CASES.md` (optional) -- test cases viết tay, nếu có QA agent ưu tiên dùng

Nếu thiếu task-graph.json: suggest chạy `/product-step2-taskgraph {folder}` trước.
Nếu thiếu PRD/SRS/SPEC: suggest chạy `/product-step1-brief-to-spec {folder}` trước.

Không dùng cho:

- Feature nhỏ (< 3 ngày, < 10 task) -- overhead quá lớn
- Module chưa có task-graph.json -- phải chạy pipeline docs trước

## Input & Precondition Check

User invoke bằng 1 trong các cách:

- `/product-step3-code <path-to-module-folder>`
- `/product-step3-code` (không arg) -> HỎI chủ brain đường dẫn module folder
- Tự nhiên: "chạy dev team cho module tài sản", "implement module X" -> parse path từ câu hỏi, nếu không rõ thì hỏi lại

Bước precondition (làm trước mọi thứ):

1. Verify folder tồn tại
2. Verify có đủ 5 file bắt buộc (README, PRD, SRS, SPEC, task-graph.json). Thiếu file nào in ra danh sách và dừng.
3. Parse `task-graph.json` -- verify JSON hợp lệ, có `tasks[]` + `phases{}` + `conventions{}`
4. Detect project type: TypeScript? (check tsconfig.json) -> ghi vào config
5. Báo cáo tóm tắt cho chủ brain trước khi hỏi 5 câu:
   ```
   Module: {module-name}
   Folder: {folder-path}
   Tasks: {count} tổng ({count-by-phase by P0/P1/P2/P3})
   Types: backend={N}, frontend={N}, migration={N}, test={N}, ops={N}
   TEST-CASES.md: {có / không có}
   Estimate: {sum estimate_hours} giờ
   TypeScript: {có / không}
   ```

## Token Cost Estimation

Trước khi hỏi setup, ước lượng token cost:

```
Ước lượng cost:
- Tasks: {N}
- Agent calls dự kiến: {N tasks} x 2 (specialist + QA) + {phase count} reviews = {total}
- Nếu retry trung bình 10%: +{extra} calls
- Model cost: Opus ~{estimate}, Sonnet ~{estimate}
- Recommend dùng Sonnet cho: test agent, simple CRUD tasks

Lưu ý: đây là ước lượng, actual cost phụ thuộc retry rate và task complexity.
```

## 5 Câu hỏi Setup (bắt buộc trước khi chạy)

### Hỏi 1 -- Model per agent role (default Opus)

Hiển thị bảng gợi ý rồi hỏi 1 câu đóng:

```
Chọn model cho từng agent (mặc định = Opus -- frontier Claude hiện tại):

| Role           | Default | Lý do gợi ý                              | Alternative     |
|----------------|---------|------------------------------------------|-----------------|
| Orchestrator   | Opus    | Planning phức tạp, quản lý dependency    | Sonnet (rẻ hơn) |
| Backend Agent  | Opus    | Logic nghiệp vụ phức tạp, TDD            | Sonnet          |
| Frontend Agent | Opus    | Component nested, state management       | Sonnet          |
| Migration Agent| Opus    | Risk cao, idempotent, schema complex     | Sonnet          |
| Test Agent     | Sonnet  | Viết test theo pattern, không quá khó    | Opus (edge case)|
| QA Agent       | Opus    | Judgment chất lượng, compare vs SPEC     | Sonnet          |
| Review Agent   | Opus    | Đọc diff toàn bộ phase, judgment cao     | Sonnet          |

Dùng tất cả Opus (frontier)? [Y/n]
Nếu n -> hỏi từng role.
```

Lưu choice vào `config.agents.{role}.model`.

### Hỏi 2 -- Execution mode

```
Chọn chế độ chạy:
1. Auto-sequential (MẶC ĐỊNH): chạy tuần tự P0 -> P1 -> P2 -> P3 đến hết, không dừng
2. Step-by-step: sau mỗi phase dừng lại để chủ brain review + confirm trước khi chạy phase tiếp theo

Chọn [1/2] (Enter = 1):
```

Lưu vào `config.mode` = `auto-sequential` hoặc `step-by-step`.

### Hỏi 3 -- Phase filter

```
Chạy phases nào? (mặc định: all)
1. Chỉ P0 (Prep)
2. P0 + P1 (Prep + MVP)
3. P0 + P1 + P2 (đến hết Financial)
4. All (P0 -> P3)
5. Custom -- chỉ định phase cụ thể (vd: P1,P2)

Chọn [1-5]:
```

Lưu vào `config.phases` = mảng phase IDs.

### Hỏi 4 -- Max retry + escalation

```
Số lần retry tối đa khi QA fail (default 3):
Nếu fail sau max retry -> escalate lên chủ brain ngay lập tức hay chỉ ghi log + skip tiếp task sau? [escalate/skip] (default: escalate)
```

Lưu vào `config.max_retry` (int) + `config.on_max_retry` = `escalate` hoặc `skip`.

### Hỏi 5 -- Parallel execution

```
Cho phép chạy song song các task independent? (mặc định: có)
- Có (Y): chạy tối đa {N} task cùng lúc khi không có dependency lẫn nhau -> nhanh hơn 3-5x
- Không (n): chạy tuần tự từng task -> dễ debug hơn

Chọn [Y/n] (Enter = Y):
Max parallel tasks (default 3, max 5):
```

Lưu vào `config.parallel` = true/false + `config.max_parallel` = int.

### Lưu config

Sau khi chủ brain trả lời 5 câu, ghi file:

```
{module-folder}/.product-dev-team/config.json
```

Format:

```json
{
  "version": "2.0",
  "created_at": "<ISO-timestamp>",
  "module_folder": "<absolute-path>",
  "is_typescript": true,
  "agents": {
    "orchestrator": { "model": "opus" },
    "backend":      { "model": "opus" },
    "frontend":     { "model": "opus" },
    "migration":    { "model": "opus" },
    "test":         { "model": "sonnet" },
    "qa":           { "model": "opus" },
    "review":       { "model": "opus" }
  },
  "mode": "auto-sequential",
  "phases": ["P0", "P1", "P2", "P3"],
  "max_retry": 3,
  "on_max_retry": "escalate",
  "parallel": true,
  "max_parallel": 3,
  "build_check_interval": 5,
  "integration_test_interval": 10
}
```

## Execution Flow

```
LOAD task-graph.json
FILTER tasks theo config.phases
LOAD task-status.json (nếu đã có -> resume with dirty check)
TOPO SORT theo depends_on

FOR each phase in config.phases (theo thứ tự):
    task_counter = 0

    WHILE còn task unblocked trong phase:

        IF config.parallel:
            batch = get_parallel_batch()   # tối đa config.max_parallel tasks independent
            RUN batch in parallel (spawn multiple agents cùng lúc)
            COLLECT results
            FOR each result: run QA, handle pass/fail
        ELSE:
            task = next_unblocked_task()
            IF task.status === "completed": skip
            RUN single task (specialist + QA)

        task_counter += batch.length (hoặc 1 nếu sequential)

        # Build check mỗi N tasks
        IF task_counter % config.build_check_interval === 0:
            RUN build_check()
            IF build broken: STOP phase, escalate

        # Integration test mỗi M tasks
        IF task_counter % config.integration_test_interval === 0:
            RUN integration_test()
            IF critical failures: warn chủ brain

    # End of phase
    RUN type_check() nếu TypeScript project
    RUN full_test_suite()
    review_result = spawn_review(phase, config.agents.review.model)
    WRITE {module-folder}/PHASE-{phase}-REPORT.md

    IF config.mode === "step-by-step":
        SHOW chủ brain phase report + diff summary
        WAIT chủ brain confirm -> tiếp phase sau hoặc abort

# All phases done
BUILD PR description
IF git remote có -> tạo branch + push + gh pr create
ELSE -> in PR description + thông tin cho chủ brain tự push
```

### Parallel batch selection: `get_parallel_batch()`

1. Lấy tất cả tasks có `status` in `["pending", "failed_transient"]`
2. Filter: tất cả `depends_on` đều `status === "completed"`
3. Filter: phase khớp phase đang chạy
4. Sort theo priority: migration -> backend -> frontend -> test
5. Lấy tối đa `config.max_parallel` tasks
6. Verify: không có 2 task trong batch cùng modify 1 file (check `output_file`)
7. Return batch

### Single task selection: `next_unblocked_task()`

1. Task `status` in `["pending", "failed_transient"]`
2. Tất cả task trong `depends_on` có `status === "completed"`
3. Phase khớp phase đang chạy
4. Ưu tiên theo thứ tự: migration -> backend repo -> backend service -> backend controller -> backend trigger -> frontend component -> frontend page -> test
   (Đơn giản: giữ nguyên thứ tự trong task-graph.json -- task đã sắp xếp hợp lý)

### Spawn specialist

Dùng Agent tool với subagent_type = `general-purpose`, model = `config.agents[task.type].model`. Prompt theo template trong `AGENT-BRIEFS.md` tương ứng task.type:

- `backend` -> Backend Agent brief
- `frontend` -> Frontend Agent brief
- `migration` -> Migration Agent brief
- `test` -> Test Agent brief
- `ops` -> Ops Agent brief (nếu task-graph có)

Specialist return JSON. Orchestrator parse + lưu `output_files`.

### Spawn QA

Sau mỗi task, spawn QA agent (model = `config.agents.qa.model`) với QA brief (AGENT-BRIEFS.md section QA).

QA ưu tiên nguồn test:

1. Nếu `{module-folder}/TEST-CASES.md` tồn tại -> đọc, tìm test cases có match:
   - Tag/section match `task.srs_refs` (ví dụ TEST-CASES ghi "FR-AS-001" thì match task có srs_refs chứa FR-AS-001)
   - Hoặc section match `task.spec_section`
2. Nếu không có match hoặc file -> đọc SRS S3.2 với FR trong `task.srs_refs`, convert Given-When-Then AC thành test.

QA viết file test (naming convention theo pattern project) + chạy test.

### Build check

Chạy build command sau mỗi `config.build_check_interval` tasks (default 5):

```
IF TypeScript: tsc --noEmit (type check)
IF build script exists: npm run build / yarn build / bun run build
```

Nếu build fail:
- Log lỗi cụ thể
- Xác định task nào gây lỗi (git blame + error file)
- Spawn specialist agent fix build error
- Nếu fix thành công: tiếp tục
- Nếu fix fail: escalate

### Integration test

Chạy full test suite sau mỗi `config.integration_test_interval` tasks (default 10):

```
{test_runner} test (yarn test / bun test / npm test)
```

Mục đích: phát hiện conflict giữa các tasks (import cycle, state conflict, duplicate names).

Nếu có failure:
- Phân loại: test fail từ task nào?
- Nếu < 3 failures: spawn specialist fix
- Nếu >= 3 failures: warn chủ brain, hỏi tiếp hay dừng

### Type check (TypeScript projects)

Nếu `config.is_typescript === true`, chạy `tsc --noEmit` tại:
- Sau mỗi build check
- Cuối mỗi phase (trước review)

Type errors được fix ngay bởi specialist agent trước khi tiếp tục.

### Retry & Escalation

- Retry: pass `qa_result.failures[]` + previous implementation diff vào specialist prompt, yêu cầu fix
- Escalate payload (khi escalate):
  ```
  Task {task.id} FAIL sau {max_retry} lần retry.
  Lý do QA: {last_qa_result.failures}
  File: {output_file}
  Spec: {spec_section}
  Đề xuất: (a) fix tay rồi resume, (b) skip task, (c) abort phase.
  ```

### Escalation UX

Khi cần escalate hoặc chờ chủ brain:

1. Ghi state hiện tại vào task-status.json (persist)
2. In message rõ ràng:
   ```
   PAUSED -- cần quyết định từ chủ brain.

   {escalation payload}

   Để tiếp tục, chủ brain gõ 1 trong:
   - "resume" hoặc "tiếp tục" -- tiếp tục từ task hiện tại (chủ brain đã fix tay)
   - "skip" hoặc "bỏ qua" -- skip task này, tiếp task sau
   - "abort" hoặc "dừng" -- dừng toàn bộ, ghi report
   - "retry" hoặc "thử lại" -- reset retry counter, chạy lại task
   ```
3. Orchestrator đọc input chủ brain rồi tiếp tục. Nếu session timeout, chủ brain invoke lại skill -> resume từ task-status.json.

### Review phase cuối

Spawn Review Agent (model = `config.agents.review.model`) với brief từ `AGENT-BRIEFS.md` section Review:

- Đọc `git diff {base}..HEAD --stat` + full diff theo phase
- Validate vs SPEC section liên quan
- Flag: inconsistency pattern, missing error handling, TODO sót, security issue
- Ghi `{module-folder}/PHASE-{phase}-REPORT.md` format chuẩn

## Task State Management

File `{module-folder}/.product-dev-team/task-status.json` persist qua các session:

```json
{
  "version": "2.0",
  "started_at": "2026-04-15T10:00:00Z",
  "last_updated_at": "2026-04-15T14:30:00Z",
  "current_phase": "P1",
  "config_ref": ".product-dev-team/config.json",
  "file_hashes": {
    "packages/functions/src/middleware/hasTag.js": "sha256:abc123..."
  },
  "tasks": {
    "BE-P0-001": {
      "status": "completed",
      "started_at": "2026-04-15T10:01:00Z",
      "completed_at": "2026-04-15T10:18:00Z",
      "retries": 0,
      "output_files": ["packages/functions/src/middleware/hasTag.js"],
      "output_hashes": { "packages/functions/src/middleware/hasTag.js": "sha256:abc123..." },
      "qa_result": "PASS",
      "qa_tests_run": 5,
      "qa_test_source": "SRS-AC-generated",
      "specialist_model": "opus",
      "agent_id": "specialist-be-001-abc123"
    },
    "BE-P0-006": {
      "status": "failed",
      "retries": 3,
      "last_failure": "QA: assertion failed in migrateLegacyAssets.test.js:45 expected _legacyMigrated=true got undefined",
      "escalated_at": "2026-04-15T11:02:00Z"
    }
  },
  "phase_reports": {
    "P0": "PHASE-P0-REPORT.md"
  },
  "build_checks": [
    { "at_task": 5, "result": "pass", "timestamp": "2026-04-15T10:30:00Z" },
    { "at_task": 10, "result": "pass", "timestamp": "2026-04-15T11:00:00Z" }
  ],
  "integration_tests": [
    { "at_task": 10, "passed": 42, "failed": 0, "timestamp": "2026-04-15T11:01:00Z" }
  ]
}
```

### Resume behavior -- with dirty check

Khi chủ brain invoke lại skill trên module đã chạy dở:

1. Đọc `config.json` -> nếu có, hỏi chủ brain dùng config cũ hay setup lại (default: dùng cũ)
2. Đọc `task-status.json` -> xác định task cuối cùng hoàn thành
3. Dirty check: cho mỗi completed task, verify output file hash:
   - Tính SHA256 hash hiện tại của output_files
   - So sánh với `output_hashes` trong task-status.json
   - Nếu hash khác: warn chủ brain "file {path} đã bị sửa ngoài pipeline, task {id} có thể cần re-QA"
   - chủ brain quyết định: re-QA, keep as-is, hoặc re-run task
4. In tóm tắt progress: `{N} completed, {M} pending, {K} failed, {D} dirty, đang ở phase {P}`
5. Tiếp tục từ task unblocked đầu tiên chưa completed
6. Failed task có thể: retry (reset retries=0), skip manually, hoặc báo chủ brain đã fix tay để move forward

### LOCK file -- with timeout

File `.product-dev-team/LOCK`:

```json
{
  "pid": "session-id-hoặc-timestamp",
  "started_at": "2026-04-15T10:00:00Z",
  "expires_at": "2026-04-15T14:00:00Z"
}
```

Rules:
- Tạo LOCK khi bắt đầu, xoá khi xong
- Nếu LOCK tồn tại:
  - Check `expires_at`: nếu đã quá -> LOCK stale, xoá + warn chủ brain
  - Nếu chưa quá -> hỏi chủ brain: "Session khác đang chạy (started {time}). Force override? [Y/n]"
- Default expires: 4 giờ sau started_at
- Session crash -> LOCK tự hết hạn sau 4 giờ

## Spec Feedback Loop

Khi specialist agent hoặc QA agent phát hiện SPEC có vấn đề:

1. Agent return `spec_issue` trong response:
   ```json
   {
     "spec_issue": {
       "section": "SPEC S4.2",
       "problem": "API endpoint /api/assets/transfer không specify response format cho error case",
       "suggestion": "Thêm error response 409 Conflict khi asset đang trong transfer khác"
     }
   }
   ```

2. Orchestrator thu thập spec_issues, ghi vào `.product-dev-team/spec-issues.jsonl` (append)

3. Cuối mỗi phase, nếu có spec_issues:
   - Liệt kê trong PHASE-{phase}-REPORT.md section "Spec Feedback"
   - Hỏi chủ brain: "Có {N} spec issues phát hiện trong phase {P}. Update SPEC trước khi tiếp? [Y/n]"
   - Nếu Y: chủ brain update SPEC, orchestrator re-read SPEC cho phase tiếp
   - Nếu n: ghi log, tiếp tục (risk: phase sau có thể gặp issue tương tự)

4. Spec issues KHÔNG auto-update SPEC -- luôn cần chủ brain approve vì đây là design decisions.

## QA Behavior

QA Agent LUÔN ưu tiên `TEST-CASES.md` nếu có. Lý do:

- `TEST-CASES.md` được chủ brain viết tay hoặc curate từ team QA -> phản ánh intent thực tế
- SRS Given-When-Then AC là fallback: generic, đôi khi thiếu edge case chủ brain đã nghĩ ra

QA brief (chi tiết trong AGENT-BRIEFS.md):

1. Check `{module-folder}/TEST-CASES.md`
2. Nếu có: grep theo FR ID trong `task.srs_refs` hoặc section trong `task.spec_section`
3. Match không rỗng -> convert thành test code
4. Match rỗng hoặc file không tồn tại -> đọc SRS S3.2 FRs liên quan -> convert AC Given-When-Then -> test code
5. Viết test vào file test tương ứng (theo convention project -- test agent trong task-graph đã gợi ý pattern path)
6. Chạy test command của project (yarn test / bun test / npm test -- detect từ `package.json`)
7. Return `{status, tests_run, tests_passed, failures[], test_source}`

## Review & Handoff

Mỗi phase kết thúc, Review Agent sinh `PHASE-{phase}-REPORT.md` với:

```
# Phase {phase} Report -- {module-name}

Generated: {date}
Tasks completed: {N} / {M}
Tasks failed: {K} (chi tiết bên dưới)
Tasks skipped: {J}
Lines changed: +{added} -{removed}
Files touched: {count}

## Summary vs SPEC

- FR covered: {list}
- FR partial: {list + reason}
- FR skipped: {list + reason}

## Build & Type Check

- Build status: {pass/fail}
- Type check: {pass/fail/N/A}
- Type errors fixed during phase: {count}

## Integration Test

- Full suite: {pass/total}
- New failures introduced: {count}

## Inconsistency flags

- {issue 1}: {file:line} -- {suggestion}

## Spec Feedback

- {spec_issue 1}: SPEC {section} -- {problem}

## Files

{diff --stat by module}

## Test summary

- Unit tests: {pass/total}
- Integration: {pass/total}
- Coverage delta: +{N}%

## Next phase pre-check

- Blocker: {có/không}
- Manual action needed: {list}
```

Sau phase cuối cùng, orchestrator sinh PR description:

```
feat: module {module-name} -- {phases}

Refs: PRD S..., SRS S3.2, SPEC S...

## Changes
- {summary by phase}

## Test
- {coverage report}

## Risk
- {known limitation}

## Spec Issues Found
- {list from spec-issues.jsonl}

## Rollback
- {migration rollback script path if any}
```

Nếu project có `gh` CLI configured và remote -> orchestrator tạo branch `feat/{module}-{phase}` + push + `gh pr create`.
Nếu không -> in full PR description cho chủ brain paste manual.

## Escalation Rules

Ngoài max-retry, orchestrator escalate lên chủ brain trong các trường hợp sau (LUÔN pause, chờ quyết định):

1. Thiếu pattern file ghi trong `task.pattern_files` (có thể chủ brain đổi path -- không được tự đoán)
2. Task output_file đã tồn tại NHƯNG description nói "tạo mới" (có thể conflict với code khác)
3. Migration agent báo risk cao (dữ liệu production có thể hỏng)
4. Test suite fail > 5 task liên tiếp -- có thể test runner setup broken, không phải code sai
5. Build broken sau build check -- không được tiếp tục
6. Type check fail > 10 errors sau fix attempt -- systemic issue
7. 2+ tasks cùng modify 1 file ngoài dự kiến (file conflict)

Escalation format:

```
PAUSED -- cần quyết định từ chủ brain.

Đang dừng ở task {task.id}. Lý do: {reason}.
File liên quan: {files}
Context: {short context}

Để tiếp tục, chủ brain gõ 1 trong:
- "resume" -- tiếp tục (chủ brain đã fix tay nếu cần)
- "skip" -- bỏ qua task/issue này
- "abort" -- dừng toàn bộ
- "retry" -- thử lại task
- "explain" -- giải thích thêm context
```

## Example -- Demo chạy với module-tai-san

chủ brain gõ:
```
/product-step3-code projects/my-app/docs/module-tai-san
```

Orchestrator:

1. Precondition check -- pass (5 file đủ, 228 tasks, TypeScript: có)
2. Token cost estimation:
   ```
   Tasks: 228, Agent calls: ~470 (specialist+QA) + 4 reviews = ~474
   Estimated cost: $X-Y (all Opus) hoặc $A-B (mixed Opus+Sonnet)
   ```
3. In summary:
   ```
   Module: tai-san
   Tasks: 228 (P0=38, P1=110, P2=52, P3=28)
   Types: backend=140, frontend=68, migration=8, test=12
   TEST-CASES.md: không có
   Estimate: 820 giờ
   TypeScript: có
   ```
4. Hỏi 5 câu setup -- chủ brain confirm: Opus cho tất, auto-sequential, P0+P1, retry 3, escalate, parallel=3
5. Ghi `.product-dev-team/config.json`
6. Bắt đầu P0:
   - Batch 1: 3 independent migration tasks -> chạy parallel -> tất cả PASS
   - Batch 2: 3 backend tasks (depend on migrations) -> chạy parallel -> 2 PASS, 1 retry -> PASS
   - Task counter = 6 -> build check #1 -> PASS + tsc --noEmit PASS
   - ... tiếp tục đến hết P0 (38 task, ~13 batches)
   - Task counter = 10 -> integration test -> all PASS
   - Type check cuối phase -> PASS
7. Review Agent đọc diff P0 -> sinh `PHASE-P0-REPORT.md` -> 2 spec issues found -> chủ brain chọn skip
8. Mode auto-sequential -> tiếp P1 luôn
9. P1 chạy 110 task... có 1 task fail 3 lần -> escalate -> chủ brain fix tay -> gõ "resume" -> orchestrator tiếp
10. P1 hoàn tất -> Review Agent P1 -> sinh `PHASE-P1-REPORT.md`
11. chủ brain chọn dừng ở P1 -> orchestrator generate PR description + tạo branch `feat/tai-san-p0-p1` + push + open PR
12. Done -- summary:
    ```
    228 task target, 148 completed, 0 skipped, 0 failed.
    Build: PASS, Type check: PASS, Tests: 142/142 PASS
    Spec issues: 3 (logged)
    PR: https://...
    ```

## Ghi chú kỹ thuật

- Mỗi specialist agent là 1 Agent tool call riêng (context tách biệt). Không share context giữa các agent -- chỉ share qua file + task-status.json
- Parallel tasks: spawn multiple Agent calls trong cùng 1 message (Claude Code native parallel)
- LOCK file có timeout 4 giờ -- tự hết hạn nếu session crash
- Log chi tiết ghi vào `.product-dev-team/log-{timestamp}.jsonl` -- mỗi dòng 1 event (task_start, task_complete, qa_pass, qa_fail, escalate, build_check, integration_test)
- Spec issues ghi vào `.product-dev-team/spec-issues.jsonl` -- append only, chủ brain review cuối phase
- Tên branch git: `feat/{module-slug}-{phases-joined}` (vd `feat/tai-san-p0-p1`)
- Nếu project dùng bun -> `bun test`; nếu yarn -> `yarn test`; nếu npm -> `npm test`. Detect từ lockfile.
- Không tự `git commit` giữa chừng -- chỉ commit theo atomic per-task (message: `feat({module}): {task.id} {task.name}`) hoặc per-phase (config option, default per-task)
- Per-task commit giúp dễ revert task riêng lẻ nếu cần
- File hashes (SHA256) track trong task-status.json cho dirty check khi resume

## Nguyên tắc chất lượng

- Mọi specialist agent PHẢI follow pattern file 100% (naming, style, structure)
- Tiếng Việt có dấu cho comment/message; tiếng Anh cho code identifier
- Không emoji, không bold markdown trong code/comment/report
- Audit log mọi mutation (follow project convention)
- Không TODO/placeholder -- code production-ready
- Error response format consistent với project
- TypeScript projects: tsc --noEmit PHẢI pass trước khi kết thúc phase