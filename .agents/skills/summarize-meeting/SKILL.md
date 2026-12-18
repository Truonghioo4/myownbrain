---
name: summarize-meeting
description: Long meeting transcript → structured meeting note (Decisions/Actions/Open questions)
---

# /summarize-meeting

## Khi nào dùng

- Có transcript Zoom / Meet / Granola / Otter export.
- Recording dài > 30 phút, không thể đọc lại hết.
- Khác `/meeting` (capture meeting NEW) — skill này xử lý transcript đã có.

## Quy trình

1. Input: ask file path transcript hoặc paste text.
2. Detect format (Zoom có "Speaker: text", Granola có time-stamped, raw có thể không structure).
3. Extract:
   - **Topic** — infer từ 5 phút đầu hoặc filename
   - **Attendees** — từ "X: ..." patterns, Zoom header, hoặc hỏi
   - **Date** — từ filename (vd `meeting-2026-05-28.txt`) hoặc hỏi
   - **Decisions** với rationale ngắn (1 câu why)
   - **Action items** — Owner — Action — Deadline. Thiếu owner/deadline: flag "(?)"
   - **Open questions** — câu hỏi chưa resolve trong meeting
   - **Key quotes** — 2-3 câu đắt giá (decision rationale, hot take)
4. Slugify topic → path `20-meetings/${DATE}-${SLUG}.md`.
5. Tạo file theo template.
6. Auto wikilink attendees `[[Name]]`.
7. Output: file + top decisions/actions.

## Template

```markdown
---
type: meeting
date: YYYY-MM-DD
attendees: [Name1, Name2]
source: transcript
project: [[Project]]
---

# Topic — YYYY-MM-DD

## Context

(1-3 dòng why meeting)

## Attendees

- [[Name1]]
- [[Name2]]

## Decisions

- **Decision A** — Rationale: <1 câu>
- **Decision B** — Rationale: <1 câu>

## Action items

- [[Owner]] — Action — Deadline YYYY-MM-DD
- [[?]] — Action — Deadline (?)

## Open questions

-

## Key quotes

> "Quote"
> — [[Person]]

## Source

- Transcript file: <path>
```

## Notes

- KHÔNG bịa attendees / decisions — nếu transcript không clear, flag "(?)" và yêu cầu user verify.
- Action items có owner+deadline → suggest add Trello (theo CLAUDE.md).
- Transcript dài: chia chunk nếu > 50k chars, process từng chunk rồi merge.
- KHÔNG lưu full transcript vào vault — chỉ summary. Transcript gốc có thể link path nếu cần.
- Nếu detect sensitive content (salary, personal): flag và hỏi confirm trước khi save.
