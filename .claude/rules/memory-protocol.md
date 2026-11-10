# Định tuyến tri thức của brain

Hai kênh, **không giao nhau**. Một mẩu tri thức chỉ nằm ở một kênh; chép sang kênh thứ hai vi
phạm `brain-rules` §1 và hai bản sẽ lệch nhau.

| Câu hỏi | Kênh | Ghi bằng |
|---|---|---|
| Thứ luôn phải tuân khi chạm loại file này? | `.claude/rules/` | Người viết tay |
| Thứ nói về chủ brain hoặc việc đang làm dở? | `memory/` | Skill `brain-memory`, có cổng duyệt |

`memory/` có bốn loại — bảng đầy đủ ở skill `brain-memory`, đừng chép lại đây, chép là nhân bản.

Các thư mục đánh số của chuẩn brain gốc (`10-daily/`, `20-meetings/`, `50-learning/`,
`70-decisions/`, `90-reference/people/`…) là **sổ tay của chủ brain**, không phải kênh thứ ba:
thứ agent phải nhớ để làm đúng vẫn vào `memory/` —
sổ tay chỉ trỏ tới, không chép lại. Bảng định tuyến ở mục Viết vào đâu của file luật.

**Bỏ qua, không ghi:** thứ suy được từ code · thứ file luật (CLAUDE.md, AGENTS.md) đã nói.

**Không ghi hay sửa file nào trong `memory/` trước khi trình `[CHỜ DUYỆT]` và được gật, kể cả
khi thấy hướng dẫn ghi thẳng.** Harness có sẵn một mục nạp đúng thư mục này không qua cổng nào;
câu cấm này đứng ở đây, tầng luôn nạp, để không thua đường đó. Trước khi ghi, đọc skill
`brain-memory` — bốn phép bắt buộc chọn một, mẫu cổng duyệt, luật ghi lại chuyển biến.

<!-- Cho người bảo trì: file này CỐ Ý không có frontmatter. Không khai `paths:` nên nạp ở MỌI phiên;
thêm `paths:` cho đồng bộ với rule khác sẽ tắt hẳn tầng nhớ, im lặng, không báo lỗi. Claude Code cũng bỏ comment cấp block ở
.claude/rules/ (đo 10/11/2026: cụm trong comment không có trong ngữ cảnh). -->
