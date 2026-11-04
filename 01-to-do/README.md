# 01-to-do — Việc tôi sẽ làm

Folder quản lý công việc cá nhân. Agent đọc folder này để follow-up và nhắc nhở.

Nếu bạn đã dùng Trello / Notion / Linear cho TODO, có thể bỏ qua folder này.

---

## Chọn 1 trong 2 cấu trúc

### Option 1 — Flat file (đơn giản, mặc định)

Mỗi todo là 1 file Markdown phẳng trong folder này:

```
01-to-do/
├── 2026-05-28-viet-prd-acme-v2.md
├── 2026-05-29-review-budget-q3.md
├── 2026-05-30-1-1-voi-drake.md
└── done/
    └── 2026-05-20-launch-joy-v3.md
```

**Quy tắc:**
- Tên file: `{YYYY-MM-DD}-{todo-name}.md` (date = ngày tạo)
- Xong → move vào `done/`
- Cron quét folder mỗi 2 phút, agent nhắc nếu quá Due date

**Template file:**

```markdown
---
status: todo          # todo | in-progress | done | blocked
priority: P1          # P0 | P1 | P2
created: 2026-05-28
due: 2026-06-05       # optional
---

# {Tên todo ngắn gọn}

## Why
1-2 câu giải thích tại sao việc này quan trọng.

## Done when
- [ ] Tiêu chí thành công 1
- [ ] Tiêu chí thành công 2

## Context / Links
- [[20-meetings/2026-05-28-...]]
- [[30-projects/acme]]

## Notes
Ghi chú khi làm.
```

→ Nếu bạn chọn Option 1, tự tạo file mới mỗi khi có todo. Không cần build gì thêm.

---

### Option 2 — Kanban board (3 file: backlog / in-progress / done)

```
01-to-do/
├── backlog.md          # Chưa bắt đầu
├── in-progress.md      # Đang làm (WIP limit 3-5)
├── done.md             # Xong trong tuần
└── archive/
    └── 2026-05.md      # Done > 30 ngày, gom theo tháng
```

**Workflow:**
1. Task mới → append vào `backlog.md`
2. Bắt đầu → cut sang `in-progress.md`
3. Xong → cut sang `done.md`
4. Cuối tuần → move `done.md` vào `archive/YYYY-MM.md`

**Task format (đồng nhất trong cả 3 file):**

```markdown
## [P1] Tên task ngắn
- **Owner:** chủ brain / @agent-name
- **Created:** 2026-05-28
- **Due:** 2026-06-05 (optional)
- **Why:** 1-2 câu context
- **Done when:** Success criteria rõ ràng
- **Links:** [[20-meetings/...]] [[30-projects/...]]

Sub-steps:
- [ ] Step 1
- [ ] Step 2
```

→ Nếu bạn chọn Option 2, nói **"Yes, build Option 2"** với AI agent. Agent sẽ tự tạo `backlog.md`, `in-progress.md`, `done.md`, `archive/` với template sẵn.

---

## Khi nào KHÔNG dùng folder này

- Task có team owner + deadline cứng → Trello / Linear
- Idea chưa rõ, chưa actionable → `00-inbox/`
- Recurring task (daily standup, weekly review) → Calendar, không phải folder này
