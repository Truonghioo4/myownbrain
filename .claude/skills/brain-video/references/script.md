# Viết kịch bản

## Khung (45 s; bản 30 s bỏ "cách ngây thơ", cơ chế còn 2 nhịp)

| Mốc | Nhịp | Âm tiết (VI) / từ (EN) |
|---|---|---|
| 0–2,5 s | **Hook**: khẳng định hoặc con số trái trực giác về một sản phẩm quen | 10–14 / 6–8 |
| 2,5–7 s | **Câu hỏi** "tại sao / bằng cách nào" | 18–24 / 10–13 |
| 7–13 s | **Cách ngây thơ** và vì sao hỏng (tạo khoảnh khắc "ủa?") | 25–30 / 13–16 |
| 13–33 s | **Cơ chế**, 3 nhịp, mỗi nhịp một thay đổi hình, có tên kỹ thuật | 80–95 / 42–50 |
| 33–40 s | **Lời giải + đánh đổi** | 28–34 / 15–18 |
| 40–44 s | **Câu đuôi** nối lại hook để video lặp tự nhiên | 12–16 / 7–9 |

Tổng ~165–200 âm tiết cho 45 s (VieNeu Hải Đăng đọc ~3,8–4,5 âm tiết/s); tiếng Anh ~95 từ (OmniVoice
~2,2 từ/s). Không "Tóm lại", không kêu gọi đăng ký bằng lời. Một video = một khái niệm + một lời giải,
không P1/P2. Một ví dụ thật đi xuyên suốt từ hook tới câu đuôi.

Khung ngang (`--wide`, YouTube): 45–90 s, ≤ ~380 âm tiết. Giữ đúng khung trên, chỉ giãn **cơ chế** thành 4–5
nhịp và cho **cách ngây thơ hỏng ngay trên màn** (vd: hết 5 giây → gửi lại → email thứ hai) trước lời giải.
Lời giải là một câu ngắn để làm câu lật ("Trả 200 trước, xử lý sau").

## Định dạng SCRIPT.md

```
s01 | Một cái áo, hai người mua, cả hai đều thanh toán thành công. | Một cái áo, hai người mua, cả hai đều **thanh toán thành công**.
s02 | Vậy làm sao Shopee không bán lố trong flash sale?
```

- Cột 1 = lời **đọc**: viết theo cách đọc — số và ký hiệu ra chữ ("một", "lớn hơn không", "mười nghìn").
  Thuật ngữ tiếng Anh giữ nguyên ("request", "database"); VieNeu đọc được kiểu trộn này.
- Cột 2 (tuỳ chọn) = **phụ đề** hiển thị, được viết số và ký hiệu ("1", "> 0"). Thiếu thì dùng cột 1.
- Đánh dấu màu trong cột phụ đề, khớp màu sơ đồ: `**vàng**` từ khoá · `++xanh++` đúng · `--đỏ--` sai ·
  `^^cyan^^` đang nói tới. Bọc cả cụm nhiều từ: `**thanh toán thành công**`.
- Code có `++`, `--`, `**` (`count++`, `i--`, `a**b`) phải bọc backtick: `` `count++` `` — giữ nguyên ký tự,
  tô cyan. Không bọc thì ký tự bị hiểu thành dấu màu và mất khỏi phụ đề.
- Mỗi câu ≤ ~22 âm tiết để phụ đề và cảnh theo kịp; câu dài thì tách.
- Câu kết thúc bằng `?` `!` `…` được nghỉ dài hơn (0,5 s) — dùng cho câu hỏi và chỗ "ủa?".

## Sự thật

Mọi cơ chế, con số, tên kỹ thuật phải đúng. Không chắc → tra (WebSearch / tài liệu chính thức) trước
khi đưa anh duyệt, và ghi nguồn ở cuối SCRIPT.md (dòng không bắt đầu bằng `sNN` không bị đọc). Số minh
hoạ thì ghi rõ là minh hoạ. Nói "Shopee/Grab làm thế này" chỉ khi có nguồn; không có thì nói "các hệ
thống flash sale thường…".

## Tiêu đề và mô tả đăng (ghi vào PUBLISH.md)

- Tiêu đề: câu hỏi Title Case + một con số hoặc tên sản phẩm, ≤ 2 emoji, 3–4 hashtag.
  Ví dụ: `Flash Sale 0đ: Sao Không Bán Lố 1 Cái Áo? 🛒 #flashsale #database #laptrinh`.
- Mô tả: 1–2 câu tóm ý + dòng `Giọng đọc được tạo bằng AI.` (VI) / `AI-generated voice.` (EN).
- Bản EN (OmniVoice, CC BY-NC): thêm dòng `Voice: OmniVoice (k2-fsa), CC BY-NC 4.0` và **không** bật kiếm
  tiền, không quảng cáo khoá học trên kênh EN.
- Nhạc CC BY (nếu có) phải ghi nguồn trong mô tả.
