---
name: weekly
description: End of week — aggregate daily notes tuần này thành weekly review (wins/lessons/carry-over)
---

# /weekly

## Khi nào dùng

- Cuối tuần (chiều thứ Sáu hoặc Chủ nhật).
- Trước khi planning tuần sau.

## Quy trình

1. Tính tuần ISO hiện tại: `YEAR=$(date +%G); WEEK=$(date +%V); TAG="${YEAR}-W${WEEK}"`.
2. List `10-daily/*.md` thuộc tuần (Mon-Sun của tuần ISO).
3. Đọc từng daily, extract:
   - **Done**: bullets đã tick `- [x]`
   - **Learned**: section "Learned"
   - **Open items**: bullets chưa tick còn relevant
   - **Decisions made**: link tới `70-decisions/` trong tuần
   - **People interacted**: tên trong `[[Person]]` wikilink
4. Cross-ref `20-meetings/` files trong tuần để đếm meeting + attendees.
5. Tạo `50-learning/weekly/${TAG}.md` theo template dưới.
6. Output: file path + 3-bullet TL;DR ra terminal.

## Template

```markdown
---
type: weekly-review
week: YYYY-Www
start: YYYY-MM-DD
end: YYYY-MM-DD
---

# Tuần YYYY-Www

## Top wins (3-5)

-

## Lessons (3-5)

-

## Decisions made

- [[YYYY-MM-DD-<slug>]]

## People interacted

- [[Name]] — context

## Open carry-over → tuần sau

-

## Next week — Top 3

1.
2.
3.

## Daily notes nguồn

- [[YYYY-MM-DD]]
- [[YYYY-MM-DD]]
- ...
```

## Notes

- Nếu thiếu daily note vài ngày trong tuần: ghi "[gap — YYYY-MM-DD không có note]" thay vì bịa.
- Wikilink `[[YYYY-MM-DD]]` để traceable về daily nguồn.
- KHÔNG tổng hợp output report cho BU — đây là personal retro.
