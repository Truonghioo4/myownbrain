---
name: product-step1-brief-to-spec
description: Quy trình phân rã tài liệu đặc tả (Requirements Elaboration Pipeline) -- đọc README (brief/idea) và tự động sinh lần lượt PRD -> SRS -> SPEC bằng cách spawn 3 subagent Opus tuần tự, có quality gate + review gate giữa mỗi bước. Dùng cho module mới trong bất kỳ project nào khi cần đi từ ý tưởng thô đến tài liệu kỹ thuật sẵn sàng implement. Use when the user says "product-step1-brief-to-spec", "tạo PRD SRS SPEC", "phân rã tài liệu đặc tả", "spec pipeline", "từ README tạo PRD", hoặc đưa path tới folder có README.md cần mở rộng thành PRD + SRS + SPEC.
---

# Docs Brief-to-Spec Pipeline

Quy trình sinh tài liệu đặc tả theo chuẩn industry: README/BRIEF (idea) -> PRD -> SRS -> SPEC.

Mỗi bước spawn 1 subagent Opus riêng, đọc tài liệu cấp trên + codebase thực tế, sinh tài liệu cấp dưới, rồi kết thúc. Tách subagent giúp mỗi bước có context mới, không bị loãng.

Pipeline liên tục: Step 1 (brief-to-spec) -> Step 2 (taskgraph) -> Step 3 (code).

## Khi nào dùng

- chủ brain viết README.md mô tả ý tưởng/module mới -> muốn expand thành tài liệu kỹ thuật đầy đủ
- Cần PRD (product) + SRS (software requirements) + SPEC (technical design) từ brief thô
- Module đủ phức tạp để xứng đáng cả 3 tài liệu (> 5 user stories, > 3 roles)

Không dùng cho:
- Feature nhỏ (< 1 tuần dev) -- overhead quá lớn
- Brief đã rõ, chỉ cần 1 loại tài liệu

## Input

Path tới folder chứa `README.md`. Ví dụ:
- `/path/to/project/docs/module-X/` (có file README.md bên trong)

Nếu không có input rõ -> hỏi chủ brain.

## Output

Trong cùng folder với README.md, tạo 3 file:
- `PRD.md` -- Product Requirements Document
- `SRS.md` -- Software Requirements Specification (IEEE 830)
- `SPEC.md` -- Technical Specification / Design Document

## Quy trình

### Bước 0 -- README Validation (BẮT BUỘC trước mọi thứ)

Đọc README.md và verify đủ thông tin tối thiểu:

Checklist (phải có ít nhất 5/7):
1. Problem statement -- vấn đề cần giải quyết là gì?
2. Target users -- ai dùng? (roles cụ thể, không phải "users")
3. Scope -- làm gì, KHÔNG làm gì?
4. Core features -- liệt kê ít nhất 3 feature chính
5. Success criteria -- thế nào là thành công?
6. Constraints -- giới hạn kỹ thuật, business, thời gian
7. Context -- module này nằm trong hệ thống nào, liên quan gì tới code hiện có?

Nếu README thiếu > 2 mục: DỪNG, liệt kê các mục thiếu, hỏi chủ brain bổ sung trước khi tiếp.
Nếu README thiếu 1-2 mục: warn chủ brain, hỏi muốn bổ sung hay tiếp tục (agent sẽ suy luận phần thiếu).

### Bước 0.5 -- Scan codebase context

Trước khi spawn bất kỳ subagent nào, scan project để hiểu technical reality:

1. Đọc ARCHITECTURE.md, TECH-STACK.md (nếu có)
2. Scan cấu trúc thư mục (ls src/, packages/, components/, etc.)
3. Detect tech stack từ package.json / lockfile
4. Grep 3-5 file mẫu đại diện (route, service, component) để hiểu naming conventions
5. Check features đã implement: grep tên feature/module tương tự trong codebase

Lưu kết quả scan thành biến CODEBASE_CONTEXT (string) để inject vào prompt mỗi subagent.

Format CODEBASE_CONTEXT:
```
Tech stack: {framework, database, language}
Naming convention: {camelCase/kebab-case, file naming pattern}
Directory structure: {relevant dirs}
Existing related features: {list nếu có}
Key patterns: {auth, error handling, API style}
```

### Bước 1 -- Tạo PRD

Spawn 1 subagent Opus (subagent_type: general-purpose, model: opus):

Role: Principal Product Manager

Prompt template:
```
Bạn là Principal Product Manager. Đọc README và tạo PRD chất lượng cao.

Input: {FOLDER}/README.md
Output: ghi file {FOLDER}/PRD.md

Context codebase (ĐỌC KỸ trước khi viết):
{CODEBASE_CONTEXT}

Tham khảo (nếu có): {PROJECT}/docs/ARCHITECTURE.md và TECH-STACK.md

Cấu trúc PRD:
1. Tổng quan (vấn đề, mục tiêu, phạm vi, đối tượng user)
2. Business Goals + Success Metrics
3. Personas & Use cases
4. User Stories theo module con (Epic -> Story -> AC)
5. Functional Requirements (high-level)
6. Non-Functional Requirements
7. Business Rules
8. Constraints & Assumptions
9. Out of scope
10. Success Metrics & KPIs
11. Release Plan (phase)
12. Open Questions

Chất lượng:
- Tiếng Việt có dấu đầy đủ (technical term tiếng Anh)
- User stories format "Là [role], tôi muốn [action] để [benefit]" + AC cụ thể
- Focus WHAT + WHY, không phải HOW
- KHÔNG dùng emoji, KHÔNG dùng bold **
- Header ghi phiên bản 0.1 + ngày hiện tại
- KHÔNG bịa feature không có trong README. Nếu README không đề cập, ghi vào Open Questions.
- Tham chiếu existing features trong codebase nếu liên quan (tránh duplicate)

Self-review: sau khi viết xong, đọc lại toàn bộ PRD và verify:
- Mỗi user story có AC đo lường được
- Không có contradiction giữa các section
- Out of scope rõ ràng
- Sửa lỗi nếu phát hiện, rồi ghi file cuối cùng

Đọc README kỹ rồi BẮT ĐẦU viết file NGAY. Dùng Write tool.

Hoàn thành: return "PRD.md đã ghi, X sections, Y user stories, Z KB".
```

### Quality Gate 1 -- Verify PRD

Sau khi subagent kết thúc, orchestrator verify:

1. File PRD.md tồn tại + size > 5KB
2. Có đủ 12 sections (đọc headings)
3. Có ít nhất 3 user stories với AC
4. Không chứa TODO/TBD/placeholder quá 3 chỗ
5. Không chứa hallucinated features (so sánh với README: mọi feature trong PRD phải trace về README)

Nếu fail: log lỗi cụ thể, spawn lại subagent với feedback.

### Review Gate 1 -- chủ brain review PRD

In tóm tắt cho chủ brain:
```
PRD.md đã tạo:
- {N} user stories, {M} epics
- Business goals: {list ngắn}
- Out of scope: {list ngắn}
- Open questions: {count}
- Size: {KB}

chủ brain muốn review trước khi tiếp SRS? [Y/n] (Enter = tiếp luôn)
```

Nếu chủ brain chọn Y: chờ feedback, update PRD nếu cần, rồi tiếp.
Nếu chủ brain chọn n hoặc Enter: tiếp bước 2.

### Bước 2 -- Tạo SRS (từ PRD + codebase)

Spawn subagent Opus mới (context riêng):

Role: Senior Systems Analyst

Prompt template:
```
Bạn là Senior Systems Analyst viết SRS theo chuẩn IEEE 830.

Input: {FOLDER}/PRD.md (đọc kỹ)
Tham khảo: {FOLDER}/README.md, {PROJECT}/docs/ARCHITECTURE.md

Context codebase (ĐỌC KỸ):
{CODEBASE_CONTEXT}

Output: ghi file {FOLDER}/SRS.md

Cấu trúc IEEE 830:
1. Introduction (Purpose, Scope, Glossary, References, Overview)
2. Overall Description (Perspective, Functions, Users, Constraints, Assumptions, Apportioning)
3. Specific Requirements:
   3.1 External Interface Requirements (UI, hardware, software, comm)
   3.2 Functional Requirements -- ID FR-XX-NNN theo module. Mỗi FR: ID, Title, Description, Input, Processing, Output, Priority (MoSCoW), Dependencies, Acceptance Criteria (Given-When-Then)
   3.3 Non-Functional Requirements NFR-* (Performance, Security, Reliability, Usability, Maintainability, Compliance, Scalability)
   3.4 Data Requirements DR-* (conceptual)
   3.5 Business Rules BR-*
   3.6 Use Case flows UC-*
4. Traceability Matrix (PRD user story -> SRS FR)

Chất lượng:
- Tiếng Việt có dấu
- Priority MoSCoW rõ ràng
- AC đo lường được (Given-When-Then cụ thể, không generic)
- CHƯA đi vào implementation (schema, API signature)
- KHÔNG emoji, KHÔNG bold **
- Header phiên bản 0.1 + ngày hiện tại
- Viết đủ FR cần thiết -- không padding, không bỏ sót. Số lượng FR tuỳ thuộc module, không có quota cứng.
- Mỗi FR phải trace về ít nhất 1 user story trong PRD (ghi trong Traceability Matrix)

Self-review: sau khi viết xong, verify:
- Traceability matrix đầy đủ (mỗi PRD user story có ít nhất 1 FR)
- Không có FR mồ côi (FR không trace về PRD user story nào)
- AC Given-When-Then cụ thể, không chung chung ("hệ thống hoạt động đúng")
- Sửa lỗi rồi ghi file cuối cùng

Đọc PRD xong BẮT ĐẦU viết NGAY. Dùng Write.

Hoàn thành: return "SRS.md đã ghi, X FR, Y NFR, Z BR, W UC, coverage: X/Y user stories covered, N KB".
```

### Quality Gate 2 -- Verify SRS

1. File SRS.md tồn tại + size > 8KB
2. Có đủ 4 top-level sections
3. FR có format chuẩn (ID, Given-When-Then AC)
4. Traceability matrix tồn tại + không rỗng
5. Cross-check: đọc PRD user stories, verify mỗi story có ít nhất 1 FR trong matrix
6. Không có FR ID duplicate

Nếu fail: log lỗi, spawn lại subagent với feedback cụ thể (liệt kê user stories chưa covered).

### Review Gate 2 -- chủ brain review SRS

In tóm tắt:
```
SRS.md đã tạo:
- {N} Functional Requirements (Must={n}, Should={n}, Could={n}, Won't={n})
- {M} Non-Functional Requirements
- {K} Use Cases
- Traceability: {X}/{Y} PRD user stories covered ({percentage}%)
- Open gaps: {list nếu có}
- Size: {KB}

chủ brain muốn review trước khi tiếp SPEC? [Y/n]
```

### Bước 3 -- Tạo SPEC (từ README + PRD + SRS + codebase)

Spawn subagent Opus mới (đọc cả 3 file + scan codebase thực tế):

Role: Principal Software Engineer / Solution Architect

Prompt template:
```
Bạn là Principal Software Engineer. Đọc README + PRD + SRS và tạo SPEC kỹ thuật chi tiết.

Input (đọc cả 3 theo thứ tự):
1. {FOLDER}/README.md
2. {FOLDER}/PRD.md
3. {FOLDER}/SRS.md

Context codebase (ĐỌC KỸ):
{CODEBASE_CONTEXT}

Tham khảo kiến trúc project (BẮT BUỘC đọc): {PROJECT}/docs/ARCHITECTURE.md + TECH-STACK.md
Tham khảo codebase thực tế: grep/glob/read files để hiểu patterns hiện tại trước khi viết

SPEC phải đủ chi tiết để 2 dev có thể chia task và code trong 6-8 tuần. Mỗi FR trong SRS phải được cover.

Cấu trúc SPEC:
1. Introduction (Purpose, References, Glossary, Design Goals)
2. System Architecture (Context, Component, Deployment diagrams, Tech stack decisions)
3. Data Model (collections với field detail, indexes, security rules consideration, BigQuery sync)
4. API Design (Auth, route catalog bảng Method/Path/Role/Request/Response, webhooks, error handling, rate limit)
5. Business Logic / Services (responsibilities, method signatures JSDoc-style, side effects, error cases)
6. Frontend Design (routes, pages, shared components, state mgmt, realtime, forms, mobile flow)
7. Background Jobs (scheduled, Firestore triggers, PubSub)
8. Integrations (Slack, Email, APIs external, storage config)
9. Security (RBAC, security rules, audit, data protection)
10. Non-Functional Implementation (Performance, Reliability, Error handling, Caching)
11. Testing Strategy (unit, integration, E2E, data seed, migration test)
12. Migration Plan (data, schema, settings seed, backward compat)
13. Open Questions & Risks
14. Traceability Matrix (SRS FR -> SPEC section/endpoint/service)
15. Sequence Diagrams cho 3-5 flow phức tạp nhất (ASCII/mermaid)

Chất lượng:
- Tiếng Việt có dấu (technical term tiếng Anh)
- Data model: YAML-like hoặc bảng, KHÔNG dùng TypeScript interface (để dev tự convert)
- API: dạng bảng (Method | Path | Role/Tag | Request | Response | Notes)
- Service: JSDoc-style signature, KHÔNG code implementation
- KHÔNG emoji, KHÔNG bold **
- Header phiên bản 0.1 + ngày hiện tại
- Tên collection/route/service CONSISTENT với codebase hiện tại (dùng CODEBASE_CONTEXT)
- Architecture decisions: khi có trade-off, ghi rõ options đã xem xét + lý do chọn.
  Nếu decision cần human judgment (chọn database, event architecture), đưa vào Open Questions thay vì tự quyết.

Self-review: sau khi viết xong, verify:
- Traceability matrix: mỗi SRS FR có ít nhất 1 SPEC section cover
- Naming consistent với codebase (so sánh với CODEBASE_CONTEXT)
- Không có TODO/TBD quá 5 chỗ
- Sequence diagrams render đúng syntax
- Sửa lỗi rồi ghi file cuối cùng

Đọc 3 file xong BẮT ĐẦU viết NGAY. Dùng Write.

Hoàn thành: return "SPEC.md đã ghi, X collections, Y endpoints, Z services, W open questions, N KB".
```

### Quality Gate 3 -- Verify SPEC

1. File SPEC.md tồn tại + size > 15KB
2. Có đủ 15 sections
3. Traceability matrix tồn tại
4. Cross-check: đọc SRS FRs, verify mỗi FR xuất hiện trong traceability matrix
5. Data model có ít nhất 1 collection/table
6. API catalog có ít nhất 1 endpoint
7. Sequence diagrams tồn tại (search cho "```mermaid" hoặc ASCII diagram)

Nếu fail: log lỗi, spawn lại với feedback.

### Review Gate 3 -- chủ brain review SPEC

In tóm tắt:
```
SPEC.md đã tạo:
- Architecture: {summary 1 dòng}
- Data model: {N} collections/tables
- API: {M} endpoints
- Services: {K} service modules
- Open questions: {count} ({list ngắn nếu < 5})
- Traceability: {X}/{Y} SRS FRs covered ({percentage}%)
- Size: {KB}

chủ brain muốn review? [Y/n]
```

### Bước 4 -- Pipeline summary + next step

Sau khi cả 3 tài liệu hoàn tất:

```
Pipeline hoàn tất:

| Tài liệu | Size  | Key metrics                |
|-----------|-------|----------------------------|
| PRD.md    | {KB}  | {N} user stories, {M} epics|
| SRS.md    | {KB}  | {N} FRs, {M} NFRs          |
| SPEC.md   | {KB}  | {N} endpoints, {M} services|

Traceability chain:
README -> PRD: {coverage}%
PRD -> SRS: {coverage}%
SRS -> SPEC: {coverage}%

Tiếp theo: chạy /product-step2-taskgraph {FOLDER} để tạo task-graph.json
Sau đó: /product-step3-code {FOLDER} để bắt đầu implement
```

## Thực thi

Gọi 3 subagent TUẦN TỰ (không parallel -- mỗi bước phụ thuộc output bước trước). Mỗi subagent kết thúc bằng return string ngắn.

Flow: README Validation -> Codebase Scan -> PRD (+ quality gate + review gate) -> SRS (+ quality gate + review gate) -> SPEC (+ quality gate + review gate) -> Summary.

Gợi ý cho orchestrator:
- Mỗi quality gate: nếu fail lần 1, retry với feedback. Nếu fail lần 2, escalate lên chủ brain.
- Nếu subagent timeout -> dùng SendMessage để nhắc agent "ghi file ngay không suy nghĩ thêm"
- Review gate default "tiếp luôn" -- chủ brain phải chủ động gõ Y để dừng review

## Partial run

Pipeline có thể chạy partial:
- Chỉ regenerate SRS: giữ PRD + README cũ, skip bước 1
- Chỉ regenerate SPEC: đọc cả 3 file, skip bước 1-2
- Regenerate từ PRD trở đi: xoá PRD + SRS + SPEC, chạy lại từ bước 1

Khi partial run: vẫn chạy quality gate + review gate cho bước được chạy.

## Ghi chú

- Subagent Opus context 1M token, có thể đọc file dài và viết tài liệu > 50KB
- Mỗi subagent chạy 5-15 phút tùy độ phức tạp module
- chủ brain có thể review giữa các bước và update file cấp trên trước khi regenerate bước sau
- CODEBASE_CONTEXT được inject vào MỌI subagent prompt -- đảm bảo nhất quán với code thực tế

## Tên các tài liệu trong industry

- PRD = Product Requirements Document (WHAT + WHY, góc user/business)
- SRS = Software Requirements Specification, chuẩn IEEE 830 (WHAT phần mềm phải làm, đo lường được)
- SPEC = Technical / Design Specification (HOW xây dựng: architecture, data, API, algorithms)

Quy trình 3 bước này còn gọi là: Requirements Elaboration Pipeline, Spec Pyramid, Progressive Elaboration.