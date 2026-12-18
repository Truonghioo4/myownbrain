# Style khung ngang (`--wide`) — dựng cảnh trong index.html 1920×1080

Đọc `style.md` trước: class, helper, vật thể kể chuyện, SFX và luật kỹ thuật dùng chung. File này chỉ ghi
phần **khác** của khung ngang — **ngôn ngữ hình của Sydexa**, đo lại 2026-10-28 trên video "Database xử lý việc
đặt vé xem phim như thế nào?" (210 khung, bỏ đoạn quảng cáo): nền gần đen `#020408`, lưới 135 px vạch `#111F2E`
sáng ở giữa và tối dần ra mép, xám lam nhẹ góc trên phải. Màu là lõi sáng đo được: lam `focus` `#00C0FF` · xanh
lá `ok` `#12F70A` · đỏ `bad` `#F2171F` · vàng `key` `#FFDB28` · tím `brand` `#9F00FF`. Template đã đặt sẵn.
Bản cũ (pilot webhook, thread-java ngang: navy, hắt xanh ở đáy, lưới 120 px, cyan `#5BE3E8`; vàng chiếm 43 % điểm màu ở thread-java) lệch Sydexa — đừng quay lại.

## Bố cục 1920×1080

| Vùng | Toạ độ | Nội dung |
|---|---|---|
| Sân khấu | `#stage`, y 0–900 | Toạ độ trong cảnh: **x 0–1920, y 0–900**. Chữ trong vùng an toàn x 150–1770, y 60–880 |
| Phụ đề | `#captions`, y 915–1045 | `timing.py` sinh, nhóm ≤ 10 từ / 50 ký tự — không sửa tay |

**Không có tiêu đề cố định** (Sydexa không có; anh chọn bỏ ngày 2026-10-28) — chữ nhấn `.hd` giữa khung là chữ
lớn duy nhất. Phụ đề giữ nguyên.

Khung 0 = hook (cũng là thumbnail): vật chính + chữ nhấn **đã hiện** — không gọi `pop()`/`hd()`/`drawIcon()` cho
chúng ở mốc 0 (cảnh 1 gọi `scene("s1", null, end)`).

## Ngôn ngữ hình — làm thế này mới ra "chất Sydexa"

| Luật | Cách làm | Đo / nhìn từ Sydexa |
|---|---|---|
| **Mỗi tác nhân một màu suốt video** | A / Người 1 = lam `focus`, B / Người 2 = đỏ `bad`. Tên tác nhân là chữ cái `.big focus\|bad` 200 px; làn (`svg.wire path.focus\|bad`), chấm `.dot`, nhãn `.tag` cùng màu tác nhân | Làn A lam, làn B đỏ, người chạy lam/đỏ |
| **Vàng là màu thứ ba, hiếm** | ≤ 1 vật vàng mỗi cảnh (chờ, hết hạn, cảnh báo). `.label` mặc định trắng; tô màu bằng `.label focus\|ok\|bad\|key` | Vàng 1 % điểm màu; bản Java cũ 43 % |
| **Tím chốt thuật ngữ** | `.hd brand` cho tên khái niệm chính, 1–2 lần mỗi video | "RACE CONDITION" tím |
| **Nhãn không đóng hộp** | `.tag` = chữ màu + gạch chân cùng màu. Hộp viền `.neon` chỉ cho trạng thái ("đã like ✓") — chữ cùng màu viền, nền tô nhạt (template đã đặt; `.neon text` cho chữ trắng) | "ĐỌC: trống", "đặt vé thành công" |
| **Ô icon cho khái niệm song song** | `fx.py tile --icon lock --color bad --label "KHÓA"` — glyph trắng trong ô viền màu, nhãn in hoa cùng màu dưới ô. Ô 240–260 px, khe ≥ 140 px. Hiện: `pop(ô + nhãn)` rồi `drawIcon(ô)` | GIAO DỊCH · KHÓA · HẾT HẠN |
| **Icon nhân vật to, quầng đậm** | Hero 300–400 px; template đặt nét 1,9 + hai lớp quầng | Ghế H7 xanh lá |
| **Chữ nhấn đứng thẳng** | `.hd` 110–150 px, trắng + một cụm màu (`<span style="color:var(--bad)">`); khẩu hiệu viết in hoa. Không nghiêng | "2 NGƯỜI - 1 GHẾ", "3 VŨ KHÍ" |
| **Code ≤ 2 dòng là dòng rời** | `.codeline` (chữ thường, không mono), viền lam = đọc, đỏ = ghi, chú thích in hoa cuối dòng (`// GHI`); `.kw` lam, `.str` xanh lá. Nghiêng 3D: bọc trong `<div class="tilt">`. Cửa sổ `.code` chỉ khi ≥ 3 dòng | `if (seat.status == 'free')  // ĐỌC` |
| **Chuyển ý bằng nhòe, ít cắt** | Bọc cụm cũ trong `<div class="grp" id="sN-g">`, gọi `defocus("#sN-g", at)`; chữ mới đứng trước đặt `data-layout-allow-overlap` (cả `layout.py` lẫn `check` bỏ qua). `refocus` kéo cụm lại | 1,4–1,8 lần cắt/phút; cụm cũ nhòe sau chữ mới |
| **Ít vật, to, giữa khung** | ≤ 3 cụm mỗi khung; vật chính cao ~1/3 sân khấu; cụm căn giữa, không rải góc | Mật độ nét 2,3–2,5 (bản Java cũ 2,7) |

Không làm: logo/watermark của họ, đoạn quay màn hình quảng cáo khoá học, nhân vật hoạt hình riêng của kênh.

## Khuôn bố cục ngang

| Khuôn | Dùng khi | Vùng |
|---|---|---|
| **Sân khấu nhà** | A gửi B, request đi qua hệ thống — dùng lại suốt video | Dịch vụ bên ngoài `.win.doc` trái (x 150–590, y 330–590) · dây ngang y 460 (x 590–1010) · app `.win.glass` phải (x 1010–1610, y 280–660) · điện thoại nhỏ hoặc icon đích ngoài cùng phải (x 1640–1770) · vòng đếm/cổng **trên dây** (x 650–900, y 200–400) · khay hàng đợi dưới app (y 680–860) |
| **Hero** | Hook, khoảnh khắc người dùng | Điện thoại 460×660 ở x 300, y 170 · chữ nhấn `.hd` 110–130 px bên phải (x 800–1500) |
| **Câu lật** | Lời giải, một lần mỗi video | `fx.py reveal --w 1920 --s1 120 --s2 210 --y 260` — cả cảnh chỉ có nó |
| **Hai cột / Hàng bước** | So sánh, các bước | Như `style.md` nhưng nhân toạ độ x với 1,78 và giữ trong x 150–1770 |
| **Hai điện thoại + bộ đếm** | Hai người cùng làm một việc (like, đặt chỗ, mua) | Điện thoại 460×660 ở x 220 và x 1240, y 190 · bộ đếm `.big` 260 px giữa (x 760–1160, y 250–550) · chữ nhấn dưới số (y 600). Lui ra: điện thoại trượt ra hai bên + mờ, số thu về góc phải (div bọc, scale 0,35) để lộ cảnh tiếp |
| **Làn thời gian ngang** | Hai tiến trình xen kẽ — thời gian chạy sang phải | Chữ cái tác nhân `.big focus` / `.big bad` 200 px ở x 250 (top 200 / 470) · làn là dây màu tác nhân (y 330 / 600, x 470–1620) · mỗi bước một `.dot` trên làn + `.tag` cùng màu ngay trên chấm (top = y làn − 94) · vạch va chạm đỏ nét đứt dọc ở bước chen (y 230–700) — **đừng `draw()` vạch nét đứt** (`draw` ghi đè `stroke-dasharray`), hiện bằng `fromTo` opacity · không chip hộp, không trục chữ |
| **Vỡ mảnh ngang** | Một thứ thật ra là nhiều bước | Từ khoá `.hd` mono 200 px (x 540–1380, y 170) → 3 mảnh 240×100 ở y 470 (x 480 / 840 / 1200), rơi từ trên xuống · chú thích y 650 |
| **Hàng đợi ngang** | Chờ khoá, queue | Cửa (icon 200) giữa (x 860, y 300) · chip 140×100 xếp ngang bên trái (x 640 / 470 / 300, y 350) · chip đầu đi qua cửa sang phải, các chip sau dồn 170 px · icon chờ dưới hàng (y 540) |

Quay lại sân khấu nhà sau mỗi lần rời đi: cùng vị trí, cùng vật — người xem theo được câu chuyện.

## Helper riêng của khung ngang

| Helper | Dùng cho |
|---|---|
| `defocus(sel, at)` · `refocus(sel, at)` | Đẩy cụm cũ ra sau (nhòe 9 px, mờ 35 %, thu 97 %) / kéo lại. Gọi trên `div.grp`, **không** trên `.cam` (`scene()` và `push()` đã tween `.cam`) |
| `starwipe(at)` | Sao 4 cánh trắng quét phải → trái (0,85 s), che kín khung ở **at + 0,4** — đổi cảnh đúng mốc đó. **Tối đa 1 lần/video, chỉ ở cú lật** (trước câu lật); mọi chuyển cảnh khác dùng `scene()` mờ dần |

Mọi helper của khung dọc (`scene push drawIcon hd pop draw notify shove travel countdown timerEnd reveal scan …`)
có sẵn với cùng chữ ký.

## Khác khung dọc

- Video 45–90 s; mỗi cảnh 3–10 s, cảnh "sân khấu nhà" được giữ lâu (7–10 s) khi UI đang chạy.
- `push()` mặc định 1,03 (khung lớn, đẩy nhiều thấy chóng mặt).
- Chữ nhấn **không lặp nguyên văn** câu đang đọc — rút thành từ khoá/khẩu hiệu ("2 LIKE · CHỈ +1").
- `qa/sheet.png` 5 cột, mỗi giây một khung, không cắt.
