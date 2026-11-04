---
name: new-note
description: Có note nhưng không biết folder nào — Claude route giùm dựa trên content + intent
---

# /new-note

## Khi nào dùng

- Có idea/info muốn ghi nhưng không nhớ folder nào.
- Đang trong flow công việc, không muốn break để nhớ structure.

## Quy trình

1. Hỏi:
   - Nội dung note (1-3 câu hoặc paste đoạn ngắn)
   - Intent (nếu không rõ từ content): capture / decide / share / track / lesson
2. Phân loại routing theo content + intent:
   - **Idea ngẫu nhiên / brainstorm** → `00-inbox/<slug>.md`
   - **Quyết định** → STOP, redirect sang `/decision`
   - **Meeting note** → STOP, redirect sang `/meeting`
   - **TODO có deadline + owner** → STOP, suggest "Trello không phải vault"
   - **Mô tả người** (history, communication style, role) → `90-reference/people/<name>.md`
     - Nếu file tồn tại: append section mới với date heading
   - **Project context** → `30-projects/<name>.md`
   - **Bẫy kỹ thuật** đã tốn công gỡ → STOP, redirect sang `/brain:lesson` (vào `knowledge/lessons/`)
   - **Điều Claude phải nhớ** (sở thích, cách làm việc) → STOP, redirect sang `/brain:memory`
   - **Retro / bài đọc** → `50-learning/<slug>.md`
   - **How-to dài** → `60-guides/<slug>.md`
   - **Reference info** (vendor, contract, link list) → `90-reference/<slug>.md`
3. Slugify title → path.
4. Tạo file với frontmatter tối thiểu:
   ```yaml
   ---
   type: <inferred-type>
   created: YYYY-MM-DD
   tags: []
   ---
   ```
5. Body: paste content user input + heading H1.
6. Output: file path + 1 dòng "Chọn folder X vì <lý do>".

## Decision tree (logic chính)

```
Note content có dạng "Decision: ..." hoặc động từ "chose / decided"?
  → /decision
Có format meeting (attendees, time)?
  → /meeting
Có deadline + owner specific?
  → Trello (refuse save)
Mô tả 1 người (background, behavior, prefs)?
  → 90-reference/people/
Mô tả 1 project / feature / initiative?
  → 30-projects/
Bài học rút ra / "next time tôi sẽ"?
  → 50-learning/
How-to step-by-step?
  → 60-guides/
Không rõ? Default:
  → 00-inbox/
```

## Notes

- Khi không chắc: default `00-inbox/`. `/inbox-promote` sẽ pick up sau.
- Wikilink người: nếu mention `[[Name]]`, auto check `90-reference/people/<name>.md` tồn tại; nếu không, suggest tạo file người đó song song.
- KHÔNG tạo file rỗng — bắt buộc có content (dù 1 dòng).
