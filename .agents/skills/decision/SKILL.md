---
name: decision
description: Log decision với WHY + tradeoff ENFORCED — refuse save nếu thiếu, đặt review date 3 tháng
---

# /decision

## Khi nào dùng

- Sau khi quyết định gì đó quan trọng (chọn vendor, kill feature, hire/fire, đổi roadmap).
- Trước khi action thực tế — log decision trước, không phải sau.

## Quy trình

1. Hỏi từng câu (KHÔNG batch — bắt user suy nghĩ kỹ):
   - **Decision** (1 câu, imperative): vd "Kill feature livechat trên mobile app"
   - **Context**: tại sao decision này tồn tại bây giờ? (3-5 câu)
   - **WHY**: vì sao chọn option này, KHÔNG phải option khác? (3-5 bullet)
   - **Alternatives considered**: liệt kê 1-3 option đã reject và lý do
   - **Tradeoff accepted**: mình mất gì khi chọn cái này? (bắt buộc — không tradeoff = không phải decision)
   - **Reversibility**: one-way door (khó undo) hay two-way door (revert dễ)?
   - **Owner** + **Date** (default hôm nay)
2. **ENFORCE check**:
   - Nếu WHY trống / "vì tốt hơn" / "vì hợp lý" → REFUSE save. Yêu cầu suy nghĩ lại.
   - Nếu Tradeoff trống / "không có tradeoff" → REFUSE save. Yêu cầu tìm tradeoff thật.
   - Đây là rule cứng theo CLAUDE.md repo level.
3. Slugify decision title → path `70-decisions/${DATE}-${SLUG}.md`.
4. Tạo file theo template.
5. Đặt review date = hôm nay + 3 tháng. Suggest user add vào calendar/Trello.
6. Output: file + reminder "review lại ${REVIEW_DATE}".

## Template

```markdown
---
type: decision
date: YYYY-MM-DD
owner: [[Name]]
reversibility: one-way | two-way
review_date: YYYY-MM-DD (+3 tháng)
---

# Decision: <title imperative>

## Context

(3-5 câu: tại sao decision này tồn tại bây giờ)

## WHY

- (3-5 bullet vì sao chọn option này)

## Alternatives considered

- **Option A**: <mô tả> — Rejected because: <lý do>
- **Option B**: <mô tả> — Rejected because: <lý do>

## Tradeoff accepted

- (mình mất gì khi chọn cái này — phải có thật)

## Reversibility

- one-way door / two-way door
- (1 câu: nếu revert, cost là gì)

## Review

- **Review date**: YYYY-MM-DD
- **Success criteria** (kiểm tra ngày review): ...
```

## Notes

- REFUSE save với WHY/Tradeoff trống — đây không phải template optional, đây là rule.
- Two-way door decisions không cần ceremony nặng — vẫn log nhưng review_date có thể skip.
- One-way door: BẮT BUỘC review_date + success criteria cụ thể.
- Nếu chủ brain hỏi "có cần log decision nhỏ không": câu hỏi đã trả lời — nếu phải hỏi, nó là two-way door, log ngắn cũng được.
