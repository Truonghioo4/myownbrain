# Style kênh — dựng cảnh trong index.html

Công thức: khung dọc 3 dải (kiểu MTikCode) + **icon nét neon tự vẽ, chữ nhấn lớn, sơ đồ dựng dần** (kiểu
Sydexa). Màu mang nghĩa: **xanh lá `ok` = đúng · đỏ `bad` = sai · cyan `focus` = đang nói tới · vàng `key` =
nhãn, từ khoá**. Mọi class và helper đã có sẵn trong template — dùng chúng, đừng đặt màu hex mới.

Một cảnh trông "chỉn chu" khi: **nhân vật chính là một vật nhận ra được** (icon to, điện thoại, ô nhớ, đoạn
code, con số khổng lồ) — không phải hộp chữ chung chung · tối đa một chữ nhấn `.hd` đang đứng · không vật nào
chồng vật, không dây chạy qua chữ · chuyển cảnh mờ dần, không lóe sáng · có SFX nhỏ ở nhịp chính.

## Bố cục 1080×1920

| Vùng | Toạ độ | Nội dung |
|---|---|---|
| A. Tiêu đề | `#title`, y 230–420 | **≤ 20 ký tự** (một dòng ở 68 px). Chữ trong `#title-tx`, skin trên `#title`: `skin-highlighter` · `skin-pill` · `skin-glow` · `skin-sticker` |
| B. Sân khấu | `#stage`, y 460–1150 | Toạ độ trong cảnh tính từ góc trên trái sân khấu: **x 0–1080, y 0–690** |
| C. Phụ đề | `#captions`, y 1170–1320 | `timing.py` sinh — không sửa tay |
| Cấm chữ | y > 1340 | UI của TikTok/Shorts/Reels |

Khung 0 = hook: tiêu đề + vật chính của cảnh 1 đã hiện (cảnh 1 gọi `scene("s1", null, end)`).

## Khuôn bố cục — giống nhau về style, KHÁC nhau về bố cục

Kênh giữ **style** (màu, font, icon nét neon, dải tiêu đề, phụ đề); **bố cục phải đổi theo từng video**. Anh đã chê
video "y hệt cái mẫu" khi hook và lời giải dùng lại đúng khuôn của video trước. Luật:

- Trước khi dựng, đọc `LAYOUT.md` của video gần nhất trong `videos/` (thư mục mới nhất có file này). **Hook và
  cảnh lời giải không dùng lại khuôn của video đó**; các cảnh còn lại tránh lặp quá 2 khuôn.
- Mỗi video dùng ≥ 4 khuôn khác nhau, và ít nhất một cảnh **chạy hết chiều cao** sân khấu (làn dọc, hàng đợi
  dọc, số khổng lồ) — khung dọc mà mọi cảnh đều là "icon trên, chữ dưới" là phí.
- Câu lật (`reveal`) không bắt buộc — đừng dùng ở hai video liền nhau.
- Đổi skin tiêu đề (`skin-highlighter|pill|glow|sticker`) so với video trước.
- Dựng xong ghi `$D/LAYOUT.md`: mỗi dòng `sN · khuôn · một câu mô tả`, để video sau đối chiếu.

Khuôn dưới đây là gợi ý có sẵn toạ độ; khuôn mới được phép nếu `layout.py` OK.

| Khuôn | Dùng khi | Vùng (toạ độ sân khấu) |
|---|---|---|
| **Hero** | Hook, khái niệm một vật | Icon chính 240–300 px ở x 390–690, y 0–300 · số/mã to ngay dưới (y 280–380, rộng 400 căn giữa) · 2 góc dưới (x 60–440 và x 640–1020, y 440–690) cho icon phụ + `.hd` nhỏ |
| **Luồng dọc** | A gửi B, request đi qua hệ thống | Nút trên (icon 150, y 0–150) và nút dưới (y 530–680) ở giữa · **làn giữa x 460–620 chỉ có dây + chip chạy dọc dây** · chữ bên trái x 40–440, bên phải x 640–1040 |
| **Hai cột** | So sánh, hai bên làm cùng một việc | Cột trái x 40–452, cột phải x 628–1040, làn giữa x 330–750 cho chữ nhấn/công thức · hàng cao 120–140 px · hàng cuối là kết quả + vòng/dấu "=" ở giữa nối bằng dây |
| **Hàng bước** | Các bước, mốc thời gian, trước/sau | 3 hộp x 72 / 390 / 708, rộng 300, y 40–170 · nhãn trên hộp y 0 · thanh/ghi chú y 180–250 · chữ nhấn to y 270–420 · kết luận (icon hoặc 2 dòng icon+chữ) y 440–690 |
| **Số khổng lồ** | Hook bằng một con số; câu đuôi quay về số đó | `.big` 300 px (x 330–750, y 40–385, `position:absolute`) · vật lao vào từ hai mép (`travel` từ x 20 / x 980) · chữ nhấn dưới số (y 470). Thu nhỏ cả cụm về góc (`fromTo` scale 0,38 trên một div bọc) để **lộ** cảnh tiếp theo trong cùng cảnh |
| **Code tràn ngang** | Đoạn code là nhân vật | `.code` x 30–1050, chữ 40 px, cao ≤ 400 · `.ring` khoanh đúng từ khoá · mộc chéo: div bọc `transform: rotate(-7deg)` (không tween div bọc), `.hd` bên trong không có left/top |
| **Vỡ mảnh / gộp mảnh** | Một thứ thật ra là nhiều bước (hoặc ngược lại) | Từ khoá to (`.hd` 150 px, mono) ở y 30 → 3 mảnh `.neon` rơi xuống y 260 (x 90 / 430 / 770). Gộp: 3 mảnh trượt vào giữa rồi tan, khối mới (`data-swap`) nở ra đúng chỗ |
| **Làn thời gian dọc** | Hai tiến trình chạy xen kẽ (thread, request) | Ô dùng chung ở giữa trên (x 340–740, y 10–100) · đường ray nét đứt ở **mép ngoài** (x 40 / 1040), không chạy qua chip · chip A x 70–340, chip B x 740–1010, cao 60 · **thời gian đi xuống**, xen kẽ A/B, mỗi chip thấp hơn chip trước 82 px (khe 22) · dây ghi đi từ **mép trong** chip lên ô dùng chung · kết luận giữa hai làn ở y 590 |
| **Phóng to một vật** | Va chạm, tranh chấp, điểm nóng | Vật chính 500×220 ở giữa (y 140–360) · hai `packet` lao vào từ hai mép, `shake` khi chạm · nhãn bám trên vật · hàng kết luận icon+chữ ở y 560 |
| **Hàng đợi dọc** | Chờ khoá, rate limit, queue | Cửa (icon 160) ở giữa trên · chip xếp dọc xuống (y 200 / 320 / 440) · chip đầu đi lên qua cửa và tan, các chip sau dồn lên 120 px · icon chờ bên cạnh |

Chữ không bao giờ nằm trên dây hay trên icon — `layout.py` đo cả dây (`svg.wire path` tuyệt đối): dây chạy xuyên
hộp/chữ là lỗi; gạch ngang cố ý thì đặt `data-overlap-ok` trên path. Vật lao vào (`travel`) **dừng ở mép vật
đích** (dx = mép − 10 px) rồi tan — không chui vào vật; vật đích phản ứng sau (`shake`, đổi số). Vật cũ của câu
trước tan đi khi câu sau mang chữ mới tới cùng vùng — đừng để hai lớp chữ đứng sát nhau.

Số/mã không nhét vào trong icon (màn hình của icon điện thoại chỉ rộng ~55 % icon) — đặt ngay dưới icon.

## Dựng cảnh

```
<div id="sN" class="clip scene" data-start=".." data-duration=".." data-track-index="2">
  <div class="cam" id="sN-cam"> … các phần tử … </div>
</div>
```

Đặt giữa `SCENES:BEGIN/END`. Mốc lấy từ `timeline.json`: cảnh bắt đầu ở `start` câu đầu nó minh hoạ (cảnh 1
từ 0), kết thúc khi cảnh sau bắt đầu; cảnh cuối tới `duration`. Một cảnh ôm 2–4 câu (≥ 5 s) — đổi cảnh dày
hơn thì người xem thấy "chuyển quá nhanh". Id con có tiền tố cảnh (`s2-sv`). **Mọi phần tử có `left/top`
phải là class định vị tuyệt đối (`neon hd icon code bar ring dots verdict phone win packet timer reveal gate headline`)
hoặc có `position:absolute` trong style** — thiếu là bị đẩy lên góc trên trái.

Sinh icon và hạt chấm bằng `fx.py` (đừng tự chép SVG):

```
python3 $S/fx.py list                                     # 74 icon Lucide có sẵn
python3 $S/fx.py icon server --id s2-sv --size 150 --x 465 --y 0 --color focus
python3 $S/fx.py dots --id s3-d --n 30 --area 40,500,400,160 --to 540,620 --color ok
```

## Helper (đã có trong template, gọi trong khối ANIM, mốc tuyệt đối)

| Helper | Dùng cho |
|---|---|
| `scene(id, start, end)` | **Bắt buộc mỗi cảnh**: hiện dần 0,5 s, mờ dần 0,4 s trước `end`. Cảnh 1: `start=null`; cảnh cuối: `end=null` |
| `push(sel, start, d, s)` | Camera đẩy chậm `#sN-cam` suốt cảnh (s 1.04–1.06) — cảnh luôn "thở" |
| `drawIcon(sel, at, d)` | Icon tự vẽ nét — cách chính để đưa vật vào khung |
| `hd(sel, at)` | Chữ nhấn `.hd` trượt vào |
| `pop(sel, at)` | Hộp/nhãn/số hiện dịu (90 %→100 %, không nảy) |
| `draw(sel, at, d)` | Dây `path` / dấu ✓✗ vẽ dần |
| `type(sel, at, d)` | Chữ/công thức hiện như gõ |
| `lines(ids, at, step)` | Từng dòng code |
| `glow(sel, at, "r,g,b")` · `shake` · `spin` · `zoom` · `recolor` | Nhấn nhá; `spin` cho đồng hồ/vòng |
| `spawnDots` · `flowDots` | Hạt hiện rồi bay về một điểm (đừng cho bay ngang qua hộp chữ) |
| `wipe(at)` | Dải tối chéo — **tối đa 1 lần/video**, chỉ ở chỗ đổi chương lớn |

Nhịp: các vật trong một nhóm cách nhau ≥ 0,2–0,5 s; vật mới xuất hiện **đúng lúc giọng nhắc tới nó**; trong
cảnh cứ 1,5–2,5 s có một thay đổi.

## Vật thể kể chuyện (từ pilot webhook)

Khi chủ đề có **người dùng thật, dịch vụ bên ngoài, app của mình, thời hạn**, dựng bằng vật thể thay vì
chỉ icon: người xem nhận ra ngay "đây là điện thoại khách", "đây là dịch vụ bên ngoài", "đây là app". Dùng chung màu
của kênh, không thêm hex mới.

| Vật thể | Sinh / markup | Helper | Ghi chú dọc (sân khấu 1080×690) |
|---|---|---|---|
| Điện thoại + thông báo | `fx.py phone --id s1-ph --notif "Tiêu đề\|Dòng phụ" … [--icon thumbs-up] [--bad N] [--newest-top]` | `notify(id-nK, at)` · `shove(id-nK, at)` | Mặc định x 310, y 15, 460×660. Thông báo id `s1-ph-n1`… `--icon` đổi icon trong ô xanh cho đúng nghĩa (mặc định là lịch). Xếp từ trên xuống: chỉ `notify`. `--newest-top`: cái mới chen lên trên → `shove()` các cái cũ **cùng lúc** `notify()` cái mới (đẩy sai chỗ là `check` báo chồng chữ) |
| Cửa sổ | `<div class="win doc\|glass" id style="left;top;width;height">` + `<div class="wbar"><i></i><i></i><i></i><b>tên</b></div><div class="body"><div class="row">…</div><div class="row mono">…</div></div>` | `pop` | `.doc` sáng = dịch vụ bên ngoài (vd Stripe); `.glass` tối = app của mình. Thanh là `.wbar` — **đừng** dùng `.bar` (đó là thanh tiến trình, `position:absolute`) |
| Gói tin | `<div class="packet [ok\|bad\|key]" id data-overlap-ok style="left;top">orders/create</div>` | `travel(sel, at, dx, dy, d)` | Đặt ở đầu dây, `travel` chạy dọc dây rồi tan vào đích; gọi lại lần nữa cho "gửi lại" |
| Vòng đếm | `fx.py timer --id s2-t --size 150 --secs 5` | `countdown(sel, at, d, n)` · `timerEnd(sel, at, "bad"\|"ok")` | **d ≥ 0,4 × n** (mỗi số hiện ≥ 0,4 s, ngắn hơn `check` báo không kịp đọc). Thời gian nén là minh hoạ — số trên màn phải là số thật |
| Cổng kiểm | `<div class="gate" id style="left;top;height:140px">` đặt ngang dây | `scan(sel, at, "ok"\|"bad")` | Chữ ký, quyền, rate limit: gói tin đi xuyên qua |
| Câu lật | `fx.py reveal --id s4-rv --l1 "TRẢ 200 TRƯỚC," --l2 "XỬ LÝ SAU" --color ok --y 190` | `reveal(sel, at)` | Cả cảnh chỉ có nó; dòng 2 ≤ ~10 ký tự ở 150 px. Một lần mỗi video, ở chỗ lời giải. Đứng yên sau khi đáp |

Phần tử ẩn sẵn (thông báo, gói tin, chữ câu lật) có `opacity: 0` trong CSS; helper đã tắt `immediateRender`.

## Class

| Class | Ghi chú |
|---|---|
| `.icon focus\|ok\|bad\|key\|text\|muted` | Do `fx.py icon` sinh; nét 1,4, glow nhỏ |
| `.hd focus\|ok\|bad\|key\|text` | Chữ nhấn đậm nghiêng 84 px (đặt `font-size` 44–150 tuỳ khuôn), không xuống dòng |
| `.neon ok\|bad\|key` | Hộp viền neon — cho mã, kết quả, chip; **không làm nhân vật chính** |
| `.big` | Số/mã rất to, không xuống dòng (cần `position:absolute` khi đứng riêng) |
| `.label` | Nhãn nhỏ in hoa vàng |
| `.ring focus\|ok\|bad\|key` | Vòng nét đứt (bao "=" hoặc điểm hội tụ) |
| `.code` + `.ln` · `kw str num cmt err` | Cửa sổ code |
| `.bar > .fill` | Thanh tiến trình |
| `svg.wire > path.focus` + `pathLength="1"` | Dây nối; nét đứt: `style="stroke-dasharray:0.04 0.03"` |
| `.nowrap` | Chặn xuống dòng |

## SFX — `sfx.json` trong thư mục video

`[{"at": 2.85, "s": "bad", "vol": 0.35}, …]`, `s` ∈ `pop` · `click` · `tick` · `ok` · `bad` · `whoosh` ·
`glitch` (Kenney, CC0). Mặc định `vol` 0,35 (lời đọc −16 LUFS + SFX 0,35 ra đúng −16). Chỉ ở nhịp chính — **tối đa 1 tiếng mỗi 2–4 s**: icon/hộp quan
trọng hiện (`pop`), mã đổi (`tick`), sai/mất (`bad`), kết quả đúng (`ok`), wipe (`whoosh`). `timing.py` tự
đặt trễ 1 khung sau hình và xoay vòng hai bản pop/whoosh.

## Luật kỹ thuật (đã vấp, đừng lặp lại)

- Chỉ `tl.fromTo` / `tl.to`; không `gsap.from`, không `autoAlpha`/`display`/`visibility` trên `.clip`. Không CSS
  `transform` trên phần tử GSAP transform. Hai `fromTo` cùng thuộc tính trên một phần tử → cái sau
  `immediateRender: false`.
- Không `querySelector(...).getTotalLength()` lúc dựng timeline (render bị chặn `sub_timeline_script_failure`):
  nét vẽ dùng `pathLength="1"`.
- Nét chưa vẽ phải `opacity: 0` (helper đã làm): độ dài 0 + đầu nét bo tròn vẫn hiện thành **chấm lạ**.
- Không `Math.random()`, `Date.now()`, `setTimeout`, `repeat: -1`, `stagger.from: "random"`.
- Không selector đọc `style` (`[style*=…]`): lint chặn vì GSAP ghi style mỗi khung.
- Comment đánh dấu khối (`SCENES:BEGIN` …) không chứa ký tự `>`.
- Wipe sáng màu toàn sân khấu = lóe sáng (đo được bước sáng 25/255 giữa hai khung) — đừng.
- Ảnh: bọc `<img>` trong `div` rồi tween `div` (HyperFrames #5959).
- Vật hiện muộn bằng `fromTo` tự viết có `immediateRender: false` (đổi số 10→11, khối gộp, mộc) **phải có
  `opacity:0` trong style** — không thì nó hiện từ đầu cảnh và đè vật khác (`check` báo `content_overlap`).
  Helper `pop/hd/drawIcon` tự ẩn sẵn, không cần.
- `.label` trong ô hẹp: đã `nowrap`; đặt `width` đủ chữ (≈ 0,6 × 30 px × số ký tự) để `layout.py` đo đúng.
- Chữ tiếng Việt: không tách theo ký tự; Be Vietnam Pro + JetBrains Mono đã đủ dấu. Chữ đặt **top ≥ 12** trong
  sân khấu: `#stage` có `overflow:hidden`, dấu thanh của chữ in hoa ("CÁCH" → "CACH") bị cắt ở mép trên —
  `layout.py` báo.
- Không `filter: blur`/`backdrop-filter` diện rộng; glow chỉ trên vài vật.
- Không dùng meme/clip/logo của người khác; tên sản phẩm viết bằng chữ.
