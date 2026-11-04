---
name: meeting
description: Capture meeting note structured — date/attendees/decisions/actions, auto-link người + project
---

# /meeting

## Khi nào dùng

- Trong / ngay sau 1 meeting để capture nhanh.
- Khi note tay trên giấy/Slack rồi muốn structure lại.

## Quy trình

1. Hỏi 4 câu (inline, ngắn):
   - Topic? (1 câu)
   - Date? (default hôm nay)
   - Attendees? (comma-list, cả mình)
   - Project liên quan? (optional, để wikilink)
2. Slugify topic: lowercase, hyphen.
3. Path: `20-meetings/${DATE}-${SLUG}.md`. Check tồn tại; nếu có rồi → append vào cuối (không overwrite).
4. Tạo file theo template dưới. Auto wikilink mọi attendee: `[[Name]]`. Wikilink project nếu có: `[[Project]]`.
5. Hỏi user fill từng section (hoặc chủ brain tự fill sau).
6. Sau capture: scan section "Action items". Nếu có item với owner+deadline → suggest "Add lên Trello, không paste vào vault".
7. Output: file path + 3 action item top.

## Template

```markdown
---
type: meeting
date: YYYY-MM-DD
attendees: [Name1, Name2]
project: [[Project]]
---

# Topic — YYYY-MM-DD

## Context

(1-3 dòng: vì sao meeting này tồn tại, what we're trying to achieve)

## Attendees

- [[Name1]]
- [[Name2]]

## Decisions

-

## Action items

- [[Owner]] — Action — Deadline YYYY-MM-DD
- [[Owner]] — Action — Deadline YYYY-MM-DD

## Open questions

-

## Notes

-
```

## Notes

- Slugify rule: VD "Acme Q3 roadmap" → `acme-q3-roadmap`.
- Nếu có "[[Tên]] có spec missing" — vẫn tạo wikilink, để chủ brain fill sau.
- KHÔNG đặt deadline vào vault TODO — Trello là source of truth cho task có deadline (theo CLAUDE.md).
- Recurring meeting (1:1 hằng tuần với cùng người): suffix slug với `-1on1` để search.
