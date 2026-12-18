---
name: product-step2-taskgraph
description: Sinh task-graph.json từ SPEC + SRS — bước cầu nối giữa Step 1 (brief-to-spec) và Step 3 (code). Đọc SPEC sections, SRS FRs, codebase patterns, rồi phân rã thành task graph có dependency, phase, type, estimate. Use when the user says "product-step2-taskgraph", "tạo task graph", "sinh task-graph", "step 2", "spec to tasks", "phân rã task từ spec", hoặc có folder docs đủ SPEC + SRS mà chưa có task-graph.json.
---

# Step 2 — SPEC to Task Graph

Sinh `task-graph.json` từ bộ tài liệu đặc tả (SPEC + SRS + PRD). Đây là bước cầu nối giữa `/product-step1-brief-to-spec` (sinh docs) và `/product-step3-code` (implement).

## Khi nào dùng

- Đã có đủ PRD + SRS + SPEC (output của Step 1)
- Chưa có `task-graph.json`
- Muốn tự động phân rã spec thành task graph sẵn sàng cho Step 3

Không dùng cho:
- Module chưa có SPEC (chạy Step 1 trước)
- Feature nhỏ (< 10 task dự kiến) — viết tay nhanh hơn

## Input

Path tới folder chứa SPEC.md + SRS.md. Ví dụ:
- `/path/to/project/docs/module-X/`

Nếu không có input rõ, hỏi chủ brain.

## Output

File `task-graph.json` trong cùng folder, format tương thích Step 3.

## Quy trình

### Bước 0 — Precondition check

1. Verify folder tồn tại
2. Verify có SPEC.md + SRS.md (bắt buộc), PRD.md + README.md (optional nhưng warn nếu thiếu)
3. Nếu `task-graph.json` đã tồn tại: hỏi chủ brain "đã có task-graph.json, ghi đè hay merge?"

### Bước 1 — Scan codebase context

Trước khi phân rã, cần hiểu project hiện tại:

1. Đọc `ARCHITECTURE.md`, `TECH-STACK.md` (nếu có)
2. Scan codebase structure: `ls` các thư mục chính (src/, packages/, components/, etc.)
3. Detect tech stack từ package.json / lockfile
4. Detect naming conventions: grep 3-5 file mẫu để hiểu pattern (file naming, export style, test location)
5. Detect test runner: bun / yarn / npm từ lockfile

Lưu context vào biến nội bộ, không ghi file.

### Bước 2 — Phân rã SPEC thành tasks

Spawn 1 subagent Opus:

Role: Principal Technical Lead — Task Decomposition Specialist

```
Bạn là Principal Technical Lead. Đọc SPEC + SRS và phân rã thành task graph.

Input (đọc theo thứ tự):
1. {FOLDER}/SPEC.md — nguồn chính cho task decomposition
2. {FOLDER}/SRS.md — để map FR IDs vào tasks
3. {FOLDER}/PRD.md (nếu có) — context business

Context codebase:
{CODEBASE_CONTEXT} (tech stack, naming convention, thư mục, test runner)

Output: ghi file {FOLDER}/task-graph.json

Nguyên tắc phân rã:

1. GRANULARITY đúng mức:
   - 1 task = 1 file output hoặc 1 logical unit nhỏ nhất có thể test độc lập
   - Task quá lớn (> 200 LOC dự kiến): tách thành sub-tasks
   - Task quá nhỏ (< 20 LOC, chỉ thêm 1 field): gộp vào task liên quan
   - Target: mỗi task 30-150 LOC, 1-4 giờ estimate

2. DEPENDENCY chính xác:
   - Migration trước backend (schema trước logic)
   - Backend service trước controller (logic trước route)
   - Backend API trước frontend (data trước UI)
   - Shared utils/types trước consumers
   - KHÔNG circular dependency
   - Minimize dependency chain depth (target < 5 levels)

3. PHASE assignment:
   - P0 (Prep): migration, schema, shared types, middleware, config
   - P1 (MVP): core CRUD, main flows, essential UI
   - P2 (Complete): secondary flows, edge cases, advanced UI
   - P3 (Polish): optimization, analytics, admin tools, nice-to-have

4. TYPE classification:
   - migration: schema changes, data migration, seed data
   - backend: API routes, services, controllers, triggers, jobs
   - frontend: pages, components, forms, state management
   - test: dedicated test tasks (integration, E2E)
   - ops: deployment config, CI, monitoring setup

5. SPEC TRACEABILITY:
   - Mỗi task PHẢI có spec_section (SPEC section number)
   - Mỗi task PHẢI có srs_refs (array FR IDs từ SRS)
   - Mỗi FR trong SRS phải xuất hiện ít nhất 1 task — verify trước khi ghi file

6. PATTERN FILES:
   - Mỗi task ghi pattern_files: array path tới file mẫu trong codebase có cùng pattern
   - Ví dụ: task tạo API route mới → pattern_files chỉ tới route hiện có cùng style
   - Nếu không tìm được pattern file phù hợp → ghi mảng rỗng + ghi note

7. OUTPUT FILE:
   - Mỗi task có output_file: path dự kiến của file sẽ tạo/sửa
   - Follow naming convention codebase hiện tại
   - Nếu file đã tồn tại, ghi rõ "modify" trong description (không phải "create")

Format task-graph.json:

{
  "version": "1.0",
  "module": "{module-name}",
  "generated_at": "{ISO timestamp}",
  "source_docs": {
    "spec": "SPEC.md",
    "srs": "SRS.md",
    "prd": "PRD.md"
  },
  "conventions": {
    "test_runner": "{bun|yarn|npm}",
    "test_pattern": "{path pattern, e.g. __tests__/*.test.ts}",
    "naming": "{camelCase|kebab-case|etc}",
    "framework": "{Next.js|Express|etc}"
  },
  "phases": {
    "P0": { "name": "Prep", "description": "..." },
    "P1": { "name": "MVP", "description": "..." },
    "P2": { "name": "Complete", "description": "..." },
    "P3": { "name": "Polish", "description": "..." }
  },
  "tasks": [
    {
      "id": "{TYPE_PREFIX}-{PHASE}-{NNN}",
      "name": "{tên ngắn, tiếng Anh}",
      "description": "{mô tả chi tiết, tiếng Việt có dấu}",
      "type": "backend|frontend|migration|test|ops",
      "phase": "P0|P1|P2|P3",
      "depends_on": ["task-id-1", "task-id-2"],
      "spec_section": "SPEC §X.Y",
      "srs_refs": ["FR-XX-001", "FR-XX-002"],
      "pattern_files": ["path/to/example.ts"],
      "output_file": "path/to/new-file.ts",
      "action": "create|modify|delete",
      "estimate_hours": 2,
      "risk": "low|medium|high",
      "notes": "ghi chú nếu có edge case hoặc risk"
    }
  ]
}

ID prefix: MG (migration), BE (backend), FE (frontend), TE (test), OP (ops)
Ví dụ: BE-P1-015, FE-P2-003, MG-P0-001

Sau khi viết xong task-graph.json:
1. Verify: mọi FR trong SRS đều có ít nhất 1 task cover
2. Verify: không có circular dependency (DFS check)
3. Verify: task P0 không depend on P1/P2/P3
4. Đếm: total tasks, tasks per phase, tasks per type, total estimate_hours
5. Return summary: "{N} tasks ({P0}+{P1}+{P2}+{P3}), {types breakdown}, {total hours}h estimate, {coverage}% FR coverage"

Tiếng Việt có dấu cho description/notes. Tiếng Anh cho name, id, field names.
KHÔNG emoji. KHÔNG bold **.
```

### Bước 3 — Validation

Sau khi subagent ghi file, orchestrator verify:

1. Parse JSON hợp lệ
2. Đếm tasks, verify > 0
3. Check dependency graph: topological sort phải thành công (không circular)
4. Check phase ordering: task P0 không depend on P1+
5. Check FR coverage: đọc SRS, list tất cả FR IDs, verify mỗi FR xuất hiện trong ít nhất 1 task.srs_refs
6. Check pattern_files tồn tại (nếu không rỗng): glob/stat từng file

Nếu fail validation:
- Circular dependency: spawn lại subagent với lỗi cụ thể
- Missing FR coverage: spawn lại với danh sách FR thiếu
- Pattern file not found: warn chủ brain (không block — file có thể được tạo bởi task trước)

### Bước 4 — Summary cho chủ brain

In bảng tóm tắt:

```
task-graph.json đã tạo:

Module: {name}
Tasks: {total} (P0={n}, P1={n}, P2={n}, P3={n})
Types: migration={n}, backend={n}, frontend={n}, test={n}, ops={n}
Estimate: {total_hours} giờ
FR coverage: {covered}/{total} ({percentage}%)
Dependency depth: {max_depth} levels
Risk tasks (high): {count}

Sẵn sàng chạy: /product-step3-code {folder-path}
```

## Ghi chú

- Subagent cần đọc codebase thực tế (grep, glob, read) để viết pattern_files chính xác
- Estimate_hours là rough guide, không phải commitment — dùng để chủ brain ước lượng scope
- task-graph.json có thể edit tay trước khi chạy Step 3 (thêm/bớt task, đổi phase, sửa dependency)
- Nếu module quá lớn (> 300 tasks), suggest chủ brain tách thành 2+ module nhỏ hơn