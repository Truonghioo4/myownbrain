---
name: brain-video
description: Use when the user gives a tech/programming topic and wants an explainer video made from it — vertical 9:16 for TikTok, YouTube Shorts, Reels (default) or horizontal 16:9 for YouTube with --wide — in Vietnamese or English. Vietnamese triggers - làm video, video ngắn về, làm short, dựng video kiến thức, video tiếng Anh về, video ngang, video YouTube. Not for editing footage, talking-head clips, or researching video tools.
argument-hint: <topic> [--en] [--wide]
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, AskUserQuestion, WebSearch, WebFetch
---

# video — topic → MP4 dọc 30–60 s hoặc ngang 45–90 s

Giọng đọc là đồng hồ: kịch bản mỗi dòng một câu → mỗi câu một WAV → mốc câu chính xác → cảnh và
phụ đề neo vào mốc đó → HyperFrames render 1080×1920 (dọc) hoặc 1920×1080 (`--wide`, ngôn ngữ hình Sydexa).
Anh chỉ duyệt ở **3 cổng**; mọi thứ khác tự làm.

```
S=${CLAUDE_PROJECT_DIR}/.claude/skills/brain-video/scripts      # Codex: $BRAIN_ROOT/.claude/skills/brain-video/scripts
R=${CLAUDE_PROJECT_DIR}/.claude/skills/brain-video/references
```

Giọng đã chốt nằm ở `~/Workspaces/hyperframes-videos/brand/voice.json` (VI: VieNeu **Hải Đăng**; EN:
OmniVoice clone `brand/voices/en-ref.wav`, model CC-BY-NC — chỉ dùng cho kênh không kiếm tiền). Không đổi
giọng trừ khi anh bảo.

## 1. Khởi tạo

Ngôn ngữ: có `--en` hoặc anh nói "tiếng Anh" → `en`, còn lại `vi`. Khung: có `--wide` hoặc anh nói "video
ngang", "video YouTube" → `wide`, còn lại `vertical`. Topic mơ hồ ("làm video về database") → tự chọn một
góc theo công thức "sản phẩm quen + câu hỏi ngược" trong `$R/script.md`, không hỏi.

```
D=$(zsh $S/new.sh "<topic>" <vi|en> <vertical|wide> | tail -1)
```

## 2. Kịch bản → CỔNG 1

Đọc `$R/script.md`, viết `$D/SCRIPT.md` (khung hook → câu hỏi → cách ngây thơ → cơ chế → lời giải →
câu đuôi). Kiểm chứng cơ chế và con số trước khi đưa duyệt. Hiện kịch bản dạng bảng (id · lời đọc ·
phụ đề) rồi hỏi bằng **AskUserQuestion** — "Kịch bản ổn chưa?": `Duyệt` · `Sửa` (anh ghi ở Other) ·
`Viết lại góc khác`. Sửa xong hỏi lại đúng cổng này. Ghi `"gates": {"script": "ok"}` vào `video.json`.

## 3. Giọng đọc → CỔNG 2

```
python3 $S/voice.py $D                 # lần đầu: tạo mọi câu
python3 $S/voice.py $D --only s03,s05  # sau khi sửa: chỉ tạo lại câu đó
```

Đưa lệnh `afplay $D/audio/narration.wav` (anh gõ `!` ở đầu để nghe), báo tổng thời lượng. Hỏi
AskUserQuestion — "Nghe giọng đọc thấy sao?": `Ổn` · `Đọc lại câu…` (Other: id + vấn đề) · `Đọc sai từ…`
(Other: từ + cách đọc). Đọc sai từ → sửa **cột 1** của câu đó theo cách đọc (phiên âm), giữ cột 2. Dài
quá 60 s (dọc) / 90 s (ngang) → cắt câu ở cổng này, không để tới render. `Ổn` → ghi `"voice": "ok"` vào `gates`.

## 4. Căn thời gian

```
python3 $S/timing.py $D
```

Sinh phụ đề, thẻ audio, độ dài video và `$D/timeline.json` (mốc từng câu). Chạy lại sau khi viết
`sfx.json` ở bước 5. Nhạc nền: có `$D/assets/music.mp3` (YouTube Audio Library) thì tự thêm ở volume 0,14.

## 5. Dựng cảnh

Đọc `$R/style.md` — **bắt buộc**, nó chứa khuôn bố cục, vật thể kể chuyện, helper và các bẫy đã vấp. Khung
ngang đọc thêm `$R/style-wide.md` (toạ độ, ngôn ngữ hình Sydexa, sao quét). Với mỗi cảnh: chọn một khuôn, nhân
vật chính là icon (`python3 $S/fx.py icon …`) hoặc vật thể kể chuyện khi chủ đề có người dùng/dịch vụ/app
thật (`fx.py phone|timer|reveal`, `.win` `.packet` `.gate`), một chữ nhấn, gọi `scene()` + `push()`, các vật
hiện đúng lúc giọng nhắc tới. Viết cảnh giữa `SCENES:BEGIN/END`, tween giữa `ANIM:BEGIN/END`. Tiêu đề: dọc
≤ 20 ký tự vào `#title-tx`; ngang **không có tiêu đề** — chữ nhấn `.hd` giữa khung làm thay. Viết `$D/sfx.json` rồi chạy lại
`timing.py`. **Giống style, khác bố cục**: đọc `LAYOUT.md` của video gần nhất, không dùng lại khuôn của nó cho
hook và lời giải, đổi skin tiêu đề (dọc); dựng xong ghi `$D/LAYOUT.md` (mục "Khuôn bố cục" trong `$R/style.md`).

**Dựng từng cảnh, soát từng cảnh** — không sinh cả loạt rồi mới xem. Viết xong một cảnh:
`zsh $S/qa.sh $D peek <mốc>` với mốc = lúc mỗi vật mới hiện + 0,4 s và cuối cảnh; **Read `$D/qa/peek.png`**,
sửa tới khi sạch rồi mới sang cảnh sau.

## 6. QA tự động

```
zsh $S/qa.sh $D draft
```

`qa.sh` chạy `layout.py` (chồng chéo, dây xuyên chữ, tràn, thiếu định vị tuyệt đối) trước khi render — lỗi thì
dừng. Phải đạt cả năm trước bước 7: `layout: OK`; `check ok: True`; không dòng `GSAP target … not found`;
thời lượng `OK`; **Read mọi tờ `$D/qa/beats-N.png`** (khung full-size ở đầu/giữa/cuối mỗi cảnh và sau mỗi SFX)
và ghi ra cho từng khung một dòng: sạch, hoặc lỗi gì. Soát: không vật nào đè vật khác, **không dây/đường ray
chạy qua chữ**, chip không dính nhau (khe ≥ 20 px), chữ cũ đã tan khi chữ mới tới cùng vùng, chữ và phụ đề
không gãy dòng, dấu tiếng Việt đúng, không chấm lạ, sân khấu không trống quá 1 s.
`qa/sheet.png` (216 px, mỗi giây một khung) chỉ để xem nhịp — **cấm kết luận "sạch" từ tờ này**: ở cỡ đó đã
bỏ sót đường ray xuyên chip mà anh phải chỉ ra bằng ảnh. Không đạt → sửa → chạy lại.
`check` báo `layout` lỗi mà `layout.py` OK → đọc `qa/check.json` (mục `layout`): thường là vật chồng nhau
*trong lúc chuyển động* (thông báo bị đẩy đúng chỗ thông báo khác, gói tin đè chữ). Dòng `I:` là LUFS tổng —
nhắm −16…−14; to hơn −14 thì giảm `vol` SFX.

## 7. Preview → CỔNG 3

`open` đúng file `qa.sh` in ở dòng `xem:` (tên `draft-HHMMSS.mp4`, mỗi lần một tên — trình phát không giữ bản
cũ). Hỏi AskUserQuestion — "Video nháp ổn chưa?": `Render bản cuối` · `Sửa hình…` (Other) · `Sửa lời…` (quay
lại bước 3 cho câu đó, rồi 4–6). Anh chê "nháy", "chuyển nhanh", "chồng chữ" → đối chiếu mục tương ứng trong
`$R/style.md` trước khi sửa. `Render bản cuối` → ghi `"preview": "ok"` vào `gates`.

## 8. Bản cuối

```
zsh $S/qa.sh $D final
```

Viết `$D/PUBLISH.md` theo mục "Tiêu đề và mô tả đăng" trong `$R/script.md`; ghi `"status": "done"` vào
`video.json`. Báo anh: đường dẫn MP4, thời lượng, nội dung PUBLISH.md. **Không tự đăng lên nền tảng nào.**

## Làm thêm bản khung khác (dọc ↔ ngang) từ video đã duyệt

Kịch bản và giọng đã qua cổng 1–2 thì dùng lại — không viết lại, không tạo lại giọng (VieNeu đọc mỗi lần một
khác, mốc sẽ lệch):

```
D2=$(zsh $S/new.sh "<topic>" <vi|en> <format khác> | tail -1)
cp $D/SCRIPT.md $D2/ && mkdir -p $D2/audio/lines && cp $D/audio/lines/*.raw.wav $D/audio/lines/*.key $D2/audio/lines/
python3 $S/voice.py $D2     # phải in "không câu nào đổi, dùng lại audio cũ"
```

Ghi `gates` script/voice = ok rồi làm tiếp từ bước 4. **Bố cục dựng mới cho khung đó** (luật `LAYOUT.md`: video
gần nhất chính là bản khung kia) — không co giãn toạ độ của bản cũ.

## Khi bị chặn

- Lệnh `npx hyperframes …` bị từ chối quyền → báo anh, đưa đúng lệnh để anh chạy bằng `!` hoặc cấp
  quyền; không tìm đường vòng.
- `voice.py` lỗi engine → cả hai cài bằng `uv tool`, `voice.json` trỏ thẳng python của tool (khoá `python`;
  khoá `project` cũ vẫn chạy kiểu `uv run --project`):
  VieNeu `~/.local/share/uv/tools/vieneu/bin/python` — **phải ghim `onnxruntime==1.22.1`** (từ 1.23 báo
  "External data path escapes model directory"); cài lại: `uv tool install vieneu --python 3.12 --with
  "onnxruntime==1.22.1" --reinstall`. OmniVoice `~/.local/share/uv/tools/omnivoice/bin/python`, luôn
  float32 trên MPS (float16 segfault mã 139 ở một số máy).
- Thiếu `brand/voice.json` → dừng, hỏi anh chọn giọng; không tự chọn. Thiếu `brand/voices/en-ref.wav` →
  nhờ anh thu 3–10 giây giọng tiếng Anh; không lấy giọng người khác.
