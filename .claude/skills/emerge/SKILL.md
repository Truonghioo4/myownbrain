---
name: emerge
description: Khi cảm thấy drift/mất phương hướng — diagnose từ notes gần đây, surface 1 next action
---

# /emerge

## Khi nào dùng

- Cảm thấy "đang làm gì cũng dở dang", chưa xong việc nào.
- Inbox đầy, daily note 3 ngày không touch.
- Trước 1:1 với manager mà chưa biết nói gì.

## Quy trình

1. Đọc 7 daily notes gần nhất (`ls -1 10-daily/*.md | tail -7`).
2. List `00-inbox/*.md` có mtime > 3 ngày — files đang rot.
3. List `01-to-do/*.md` có deadline đã quá hạn.
4. Đọc 5 meeting gần nhất `20-meetings/`: check action items có owner = "me" mà chưa close.
5. Phân tích pattern:
   - **Né tránh**: thứ gì xuất hiện trong daily nhiều ngày nhưng không action?
   - **Rotting**: file/task quá hạn bao lâu?
   - **Stuck pattern**: 3+ meeting cùng người/topic chưa ra decision?
   - **Energy drain**: daily note nói "tired" / "stuck" / "frustrated" liên tục?
7. Output theo template — KHÔNG sugarcoat.

## Template (output ra terminal, KHÔNG ghi file)

```
=== EMERGE diagnostic ===

Bạn đang né:
- <thứ gì hover lâu không action, kèm số ngày>

Đang rotting:
- <file/task quá hạn, kèm số ngày>

Pattern thấy được:
- <vd: "3 meeting với [[X]] về topic Y, chưa decision">
- <vd: "5 ngày liên tiếp daily note nhắc 'làm slide deck' nhưng chưa start">

Bạn KHÔNG cần làm gì khác — chỉ cần làm 1 thứ này trong 30 phút:

  >>> <one concrete next action, specific tới mức ngồi xuống làm được luôn> <<<

Vì: <1 câu vì sao action này — không phải vì "quan trọng" mà vì "unblock cái khác">

=== END ===
```

## Notes

- KHÔNG output task list dài. Mục đích là wake-up, không phải plan.
- 1 next action duy nhất, cụ thể (KHÔNG "review priorities" — quá vague).
- Nếu chủ brain đã chạy `/emerge` hôm qua mà hôm nay chạy lại: flag "Hôm qua bạn cũng cần emerge — pattern lặp lại, có thể là bigger issue (burnout / wrong role / wrong project)".
- Refuse sugarcoat: nếu thấy 7 ngày daily không update, nói thẳng "bạn đã bỏ daily 7 ngày — đây là dấu hiệu drift sâu hơn".
