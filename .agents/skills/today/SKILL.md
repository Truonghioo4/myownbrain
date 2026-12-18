---
name: today
description: Start of day — mở/tạo daily note hôm nay, prefill carry-over từ note hôm qua + due TODOs
---

# /today

## Khi nào dùng

- Sáng đầu ngày, trước khi bắt đầu công việc.
- Sau khi pull brain folder từ máy khác sang.
- Bất kỳ lúc nào muốn check focus hôm nay.

## Quy trình

1. Lấy ngày hôm nay: `TODAY=$(date +%Y-%m-%d)`.
2. Check `10-daily/${TODAY}.md`. Nếu đã tồn tại: mở, hiển thị "Top 3 focus" hiện có rồi dừng.
3. Nếu chưa có: tìm daily note gần nhất (`ls -1 10-daily/*.md | tail -1`).
4. Đọc daily note hôm qua, extract:
   - Top 3 focus chưa tick (`- [ ] ...`) → section **Carry-over**
   - Section "Next step (cuối ngày)" nếu có
5. Quét `01-to-do/*.md` có deadline hôm nay/quá hạn → section **Due today**.
6. Tạo `10-daily/${TODAY}.md` với template dưới, prefill data đã thu thập.
7. Mở file. In path + 3 focus đầu tiên ra terminal.

## Template

```markdown
---
type: daily
date: YYYY-MM-DD
---

# YYYY-MM-DD

## Today's focus

- [ ]
- [ ]
- [ ]

## Carry-over (từ hôm qua)

(auto-prefill từ daily note trước)

## Due today

(auto-prefill từ 01-to-do/)

## Notes

-

## Learned

-

## Next step (cuối ngày)

-
```

## Notes

- Nếu hôm qua không có daily note (cuối tuần, nghỉ): skip section Carry-over.
- Không bịa Top 3 focus — để trống 3 checkbox, chủ brain tự fill khi mở.
- Cuối ngày, prompt user chạy lại `/today` để fill "Next step" giúp `/today` ngày mai có data.
