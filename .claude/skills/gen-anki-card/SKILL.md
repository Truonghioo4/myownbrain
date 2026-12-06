---
name: gen-anki-card
description: Tạo thẻ Anki Anh–Việt từ từ đơn, cụm từ hoặc câu ngắn, theo giao diện Blue Glass đã duyệt với chữ gọn, ảnh tùy chọn và loa phát âm. Dùng khi người dùng muốn đưa từ vựng vào Anki thật hoặc chuẩn bị nội dung cho mẫu thẻ này.
---

# Gen Anki Card

Dùng template và CSS trong `assets/` làm chuẩn giao diện. Tiêu đề 23 px, nghĩa 19 px, ví dụ 14 px, phiên âm và bản dịch 13 px. Tiêu đề, nghĩa và ví dụ xuống dòng theo chiều rộng của thẻ. Giữ ảnh pha vào vùng chữ và nút phát âm gọn cạnh IPA. Phần loa mặc định dùng TTS tích hợp của Anki qua `{{tts en_US:Expression}}` trên cả hai mặt. Nhấn vào loa để phát. Nhấn phần thân mặt trước để chuyển sang đáp án với hiệu ứng lật trên Anki Desktop; AnkiDroid dùng `showAnswer()`. Với AnkiMobile, thao tác chạm hiện đáp án do Tap Zones của ứng dụng điều khiển.

## Chuẩn bị thẻ

- Tạo một mảng JSON với mỗi phần tử có `expression` tiếng Anh và `meaning` tiếng Việt. Giữ cụm nhiều từ trong cùng một expression.
- Các khóa tùy chọn gồm `kind`, `ipa`, `example`, `example_vi`, `highlight`, `hint`, `image` và `audio`. Tất cả giá trị là văn bản thường. `highlight` khớp một đoạn trong `example`; script định dạng đoạn đó.
- Chọn một nghĩa phù hợp với ngữ cảnh người học. Viết một ví dụ tiếng Anh tự nhiên, ngắn và có bản dịch. Dùng IPA chính xác theo giọng yêu cầu, mặc định Anh–Mỹ. Khi cần, kiểm chứng cách đọc bằng từ điển gốc.
- `image` nhận đường dẫn ảnh PNG, JPG, WebP hoặc GIF, tính từ file JSON nếu là đường dẫn tương đối. Dùng giá trị `glass` để lấy ảnh kính xanh đi kèm; bỏ trường ảnh khi không cần minh họa. Dùng ảnh người dùng cung cấp nếu có.
- Để trống `audio` để Anki đọc từ hoặc cụm từ bằng giọng Anh–Mỹ. Chỉ điền đường dẫn MP3 khi người dùng đưa bản ghi hoặc yêu cầu dùng audio riêng.

## Đưa vào Anki

Anki Desktop và AnkiConnect cần đang chạy ở `127.0.0.1:8765`. Dùng deck người dùng chỉ định hoặc deck đã chọn trong phiên. Với bản thử, có thể dùng `Anki UI Demo`; khi tạo để học và không có deck được chỉ định, dùng `English Vocabulary`.

Chạy từ thư mục skill và truyền đường dẫn file JSON.

```sh
python3 scripts/gen_anki_card.py /path/to/cards.json --deck "English Vocabulary" --dry-run
python3 scripts/gen_anki_card.py /path/to/cards.json --deck "English Vocabulary"
```

Bước `--dry-run` kiểm tra dữ liệu và đường dẫn mà không thay đổi Anki. Deck mới mặc định tắt tự phát âm thanh bằng preset riêng. Khi anh yêu cầu tắt tự phát cho deck có sẵn, truyền `--tap-audio`; script sao chép thiết lập đang dùng thành preset riêng cho deck đó. Chỉ chạy lệnh ghi khi người dùng yêu cầu tạo thẻ trong Anki. Script tạo note type riêng, bỏ qua expression đã có ở deck đích và dừng nếu template của note type đã bị sửa. Nếu AnkiConnect không phản hồi, giữ JSON và báo điều kiện cần để ghi vào Anki.

Sau khi thêm, đọc lại `notesInfo` hoặc `cardsInfo` từ AnkiConnect để xác nhận deck và các mục mới. Kiểm tra ảnh có trong media và nút loa xuất hiện trên bản render hai mặt. Với TTS tích hợp, trường Audio để trống. Với MP3 riêng, xác nhận tệp tham chiếu tồn tại. Báo số thẻ được thêm và số mục trùng đã bỏ qua.
