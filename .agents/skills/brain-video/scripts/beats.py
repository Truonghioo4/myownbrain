#!/usr/bin/env python3
"""Khung full-size tại các nhịp có vật mới hiện — để soát bằng mắt ở cỡ đọc được chữ.

Dùng: python3 beats.py <video-dir> [file.mp4]     (mặc định: bản nháp mới nhất trong renders/)
Ghi:  <dir>/qa/beats/*.png (full-size) và <dir>/qa/beats-1.png… (thu 50 %: dọc 3×3, ngang 2×3 mỗi tờ)

Mốc lấy: mỗi cảnh ở +0,6 s, giữa cảnh, và 0,45 s trước khi cảnh tắt; cộng 0,45 s sau mỗi mốc SFX
(SFX đặt đúng lúc vật hiện). Sheet thu nhỏ 1 khung/giây của qa.sh KHÔNG thay được bước này: ở 216 px
mắt bỏ sót dây chạy xuyên chữ và chip dính nhau.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

FONT = "/System/Library/Fonts/Supplemental/Arial.ttf"


def main():
    vdir = Path(sys.argv[1]).expanduser().resolve()
    mp4 = Path(sys.argv[2]) if len(sys.argv) > 2 else max((vdir / "renders").glob("draft-*.mp4"), key=lambda p: p.stat().st_mtime)
    fmt = json.loads((vdir / "video.json").read_text(encoding="utf-8")).get("format", "vertical")
    html = (vdir / "index.html").read_text(encoding="utf-8")
    total = float(json.loads((vdir / "timeline.json").read_text(encoding="utf-8"))["duration"])

    times = []
    for tag in re.findall(r"<div\b[^>]*>", html):  # thuộc tính theo thứ tự nào cũng được
        cls = re.search(r'class="([^"]*)"', tag)
        if not cls or not {"clip", "scene"} <= set(cls.group(1).split()):
            continue
        sid = re.search(r'\bid="([^"]+)"', tag).group(1)
        s, d = (float(re.search(rf'data-{k}="([\d.]+)"', tag).group(1)) for k in ("start", "duration"))
        times += [(s + 0.6, f"{sid} đầu"), (s + d / 2, f"{sid} giữa"), (s + d - 0.45, f"{sid} cuối")]
    sfx = vdir / "sfx.json"
    if sfx.exists():
        times += [(float(e["at"]) + 0.45, f"sfx {e['s']}") for e in json.loads(sfx.read_text(encoding="utf-8"))]
    times = sorted((min(t, total - 0.05), why) for t, why in times if t > 0)
    picked = []
    for t, why in times:
        if not picked or t - picked[-1][0] > 0.3:
            picked.append((t, why))

    out = vdir / "qa" / "beats"
    out.mkdir(parents=True, exist_ok=True)
    for f in out.glob("*.png"):
        f.unlink()
    crop = "crop=1080:1160:0:200," if fmt == "vertical" else ""
    width, cols = (540, 3) if fmt == "vertical" else (960, 2)  # thu 50 %: đủ to để đọc chữ
    has_drawtext = " drawtext " in subprocess.run(["ffmpeg", "-hide_banner", "-filters"], capture_output=True, text=True).stdout
    label = (f",drawtext=fontfile={FONT}:text='%s':x=12:y=12:fontsize=28:fontcolor=white:box=1:boxcolor=black@0.6"
             if has_drawtext and Path(FONT).exists() else "")  # ffmpeg không có drawtext → đối chiếu bằng bảng in ra
    files = []
    for i, (t, why) in enumerate(picked, 1):
        f = out / f"b{i:03d}.png"
        vf = crop + f"scale={width}:-2" + (label % f"{t:.2f}s · {why}".replace(":", "\\:") if label else "")
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-ss", f"{t:.3f}", "-i", str(mp4), "-frames:v", "1",
                        "-vf", vf, str(f)], check=True)
        files.append(f)
    for old in (vdir / "qa").glob("beats-*.png"):
        old.unlink()
    sheets = []
    per = cols * 3
    for k in range(0, len(files), per):
        chunk = files[k:k + per]
        while len(chunk) % cols:
            chunk.append(chunk[-1])  # lấp ô trống cho đủ lưới
        sheet = vdir / "qa" / f"beats-{k // per + 1}.png"
        inputs = sum((["-i", str(f)] for f in chunk), [])
        rows = len(chunk) // cols
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", *inputs, "-filter_complex",
                        "".join(f"[{j}]" for j in range(len(chunk))) + f"xstack=inputs={len(chunk)}:grid={cols}x{rows}:fill=black",
                        str(sheet)], check=True)
        sheets.append(sheet)
    print(f"{len(files)} khung nhịp từ {mp4.name} (đọc trái→phải, trên→dưới):")
    for i, (t, why) in enumerate(picked, 1):
        print(f"  b{i:03d}  {t:6.2f}s  {why}")
    for s in sheets:
        print(f"đọc: {s}")


if __name__ == "__main__":
    main()
