---
name: notes-to-doc
description: Daily + meeting notes rời rạc → long-form doc (PRD/memo/strategy) về 1 topic
---

# /notes-to-doc

## Khi nào dùng

- Muốn viết PRD / memo / strategy doc về 1 topic.
- Đã có scattered notes (daily, meetings) trong vault — không muốn viết lại từ đầu.

## Quy trình

1. Hỏi:
   - **Topic** (1 câu — vd "Acme pricing change", "Q3 hiring plan")
   - **Timeframe** (default 30 ngày)
   - **Output format**: PRD / memo / strategy doc / decision brief
2. Search trong timeframe các folder:
   - `10-daily/*.md` (grep keyword topic)
   - `20-meetings/*.md` (grep keyword + check attendees relevant)
   - `00-inbox/*.md`
   - `50-learning/*.md`
   - `70-decisions/*.md` (decisions liên quan topic)
3. Cho mỗi file match: extract section/bullet liên quan.
4. Tổng hợp theo structure (chọn theo output format):
   - **PRD**: Problem / User / Goals / Non-goals / Solution / Open questions / Success metrics
   - **Memo**: Context / Recommendation / Reasoning / Tradeoffs / Next steps
   - **Strategy doc**: Situation / Diagnosis / Guiding policy / Coherent actions / What we're NOT doing
   - **Decision brief**: Decision / Why now / Options considered / Tradeoff / Owner / Timeline
5. Lưu vào folder phù hợp:
   - Project topic → `30-projects/<topic-slug>.md`
   - Strategy/process → `60-guides/<topic-slug>.md`
   - Hoặc `docs/` nếu chủ brain có folder đó
6. Link nguồn `[[YYYY-MM-DD]]` / `[[meeting-slug]]` / `[[decision-slug]]` để traceable.
7. Output: file + 3-bullet TL;DR (đặt đầu doc).

## Template (PRD format ví dụ)

```markdown
---
type: prd
topic: <topic>
created: YYYY-MM-DD
sources: 12 daily notes, 5 meetings, 2 decisions
---

# <Title>

## TL;DR

- (bullet 1)
- (bullet 2)
- (bullet 3)

## Problem

(extract từ daily notes phàn nàn / meeting bàn về)

## User

(ai bị ảnh hưởng)

## Goals

-

## Non-goals

-

## Solution proposed

(synthesis từ meetings + decisions)

## Open questions

(từ meeting open questions chưa close)

## Success metrics

-

## Sources

- [[YYYY-MM-DD]] — daily note
- [[meeting-slug]]
- [[decision-slug]]
```

## Notes

- KHÔNG bịa info — chỉ tổng hợp từ notes có thật.
- Nếu section thiếu data: ghi "[gap — không có note về X]" thay vì điền bừa.
- TL;DR phải <30 từ tổng. Nếu không tóm được = chưa hiểu đủ.
- Cho user review trước khi save final. Nếu user reject: lưu draft vào `00-inbox/drafts/` thay vì target folder.
