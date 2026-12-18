---
name: quarter
description: End of quarter — roll up monthly retros thành personal quarterly retro, đặt themes cho quý sau
---

# /quarter

## Khi nào dùng

- Ngày cuối quý (cuối tháng 3/6/9/12).
- Trước quarterly planning hoặc performance review.

## Quy trình

1. Xác định quý: `MONTH=$(date +%m); QUARTER=$(( (MONTH-1) / 3 + 1 ))`. Format `YEAR-Qn` (vd `2026-Q2`).
2. List 3 monthly review của quý:
   - Q1: 01-03 / Q2: 04-06 / Q3: 07-09 / Q4: 10-12
   - File path: `50-learning/monthly/YYYY-MM.md`
3. Đọc các monthly: aggregate themes, decisions, skills grown.
4. So sánh `ABOUT-ME.md` đầu quý vs cuối quý (dùng `git log -p ABOUT-ME.md --since="3 months ago"`).
5. Đọc `70-decisions/` quý này: list decision có reversibility = one-way.
6. Tạo `50-learning/quarterly/${YEAR}-Q${QUARTER}.md` theo template.
7. Output: file + suggest 3 themes cho quý sau.

## Template

```markdown
---
type: quarterly-review
quarter: YYYY-Qn
---

# Quý YYYY-Qn

## Role evolution

- **Focus đầu quý** (từ ABOUT-ME.md cũ): ...
- **Focus cuối quý** (hiện tại): ...
- **Đã thay đổi**: gì khác

## Big decisions (one-way doors)

- [[YYYY-MM-DD-<slug>]] — 1 câu impact

## Skills grown

- **Mới học**: ...
- **Cũ rỗ ra**: ...

## Relationships

- **Built**: [[Name]] — context
- **Lost / faded**: [[Name]] — context

## What surprised me

- (3 bullets — điều không lường trước được)

## Next quarter — 3 themes

1. Theme A — vì sao
2. Theme B — vì sao
3. Theme C — vì sao

## Monthly nguồn

- [[YYYY-MM]] / [[YYYY-MM]] / [[YYYY-MM]]
```

## Notes

- Đây là personal retro, KHÔNG phải BU report — viết cho chính mình.
- Themes quý sau quan trọng nhất — sẽ là input cho `/today` và `/weekly` quý sau.
- Nếu monthly review thiếu: flag rõ "data thiếu cho tháng X" thay vì bịa.
