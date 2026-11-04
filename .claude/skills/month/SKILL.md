---
name: month
description: End of month — roll up weekly reviews thành monthly retro (themes/decisions/OKR progress)
---

# /month

## Khi nào dùng

- Ngày cuối tháng hoặc đầu tháng sau.
- Trước monthly 1:1 với manager.

## Quy trình

1. Lấy tháng: `MONTH=$(date +%Y-%m)`. Xác định range ngày đầu/cuối tháng.
2. List `50-learning/weekly/*.md` có start date trong tháng.
3. Đọc các weekly: aggregate Top wins, Lessons, Decisions, People.
4. Cross-ref:
   - `70-decisions/${MONTH}-*.md` — tất cả decision tháng này
   - `20-meetings/${MONTH}-*.md` — đếm meetings, top 5 people most-met
   - `ABOUT-ME.md` section "Tôi đang focus" — so sánh với những gì thực tế làm
5. Tạo `50-learning/monthly/${MONTH}.md` theo template.
6. Output: file + 1 paragraph "tháng này tôi là ai".

## Template

```markdown
---
type: monthly-review
month: YYYY-MM
---

# Tháng YYYY-MM

## Themes (2-3 chủ đề lớn)

- **Theme A**: 1-2 câu mô tả
- **Theme B**: 1-2 câu mô tả

## Top wins

-

## Top lessons

-

## Decisions made (link)

- [[YYYY-MM-DD-<slug>]]

## People (top 5 interacted)

- [[Name]] — bao nhiêu meeting, context

## OKR / Focus progress

- **Đầu tháng tôi focus**: (từ ABOUT-ME.md)
- **Thực tế đã làm**: (từ weekly aggregates)
- **Gap**: (nếu drift)

## Carry-over → tháng sau

-

## Weekly nguồn

- [[YYYY-Www]]
- ...
```

## Notes

- Nếu chỉ có 1-2 weekly trong tháng (chủ brain skip review): vẫn chạy nhưng flag "data thiếu".
- Themes là tổng hợp pattern, KHÔNG phải list project.
- Gap analysis quan trọng — để biết "tôi đang drift hay đang execute đúng plan".
