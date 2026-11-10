#!/bin/zsh
# Kiểm tra và render một video.
# Dùng: zsh qa.sh <video-dir> [draft|final|peek <t1,t2,…>]
#   draft (mặc định): lint + check + render nháp + đo file + khung nhịp full-size (beats.py)
#   final: render bản giao (quality delivery) + đo file
#   peek <t1,t2,…>: layout + chụp nhanh các mốc (không render) — soát từng cảnh ngay khi vừa dựng
set -uo pipefail
HERE=${0:A:h}
DIR=${1:?thiếu thư mục video}; DIR=${DIR:A}; MODE=${2:-draft}
cd $DIR || exit 2
export HYPERFRAMES_NO_TELEMETRY=1 DO_NOT_TRACK=1
HF=(npx --yes hyperframes@0.8.206)
NAME=${DIR:t}

if [[ $MODE == peek ]]; then
  AT=${3:?peek cần danh sách mốc, vd 3.2,4.8}
  python3 $HERE/layout.py $DIR || { echo "!! sửa chồng chéo trước"; exit 3; }
  rm -rf qa/peek; mkdir -p qa/peek
  $HF snapshot --at $AT 2>&1 | grep -oE "[^ ]*frame-[0-9]+-at-[0-9.]+s\.png" | while read f; do cp "$f" qa/peek/; done
  n=$(ls qa/peek | wc -l | tr -d ' ')
  [[ $n -gt 0 ]] || { echo "!! snapshot không ra khung"; exit 1; }
  FMT=$(python3 -c "import json;print(json.load(open('video.json')).get('format','vertical'))")
  if [[ $FMT == wide ]]; then PW=960; PC=2; else PW=540; PC=3; fi  # thu 50 %: đủ to để đọc chữ
  ffmpeg -loglevel error -y -pattern_type glob -i "qa/peek/*.png" -vf "scale=$PW:-2,tile=${PC}x$(( (n + PC - 1) / PC ))" qa/peek.png
  echo "đọc: $DIR/qa/peek.png ($n khung, thu 50 %)"; exit 0
fi

if [[ $MODE == draft ]]; then
  echo "== layout"; python3 $HERE/layout.py $DIR || { echo "!! sửa chồng chéo trước khi render"; exit 3; }
  echo "== lint"; $HF lint 2>&1 | grep -E "✖|error\\(s\\)" | tail -5
  echo "== check"; $HF check --json > qa/check.json 2>/dev/null; rc=$?
  python3 - qa/check.json <<'PY'
import json, sys
try: d = json.load(open(sys.argv[1]))
except Exception as e: print("không đọc được check.json:", e); sys.exit()
print("check ok:", d.get("ok"))
for k in ("runtime", "layout", "motion", "contrast", "craft", "audio"):
    v = d.get(k) or {}
    if isinstance(v, dict) and (v.get("errorCount") or v.get("warningCount")):
        print(f"  {k}: {v.get('errorCount', 0)} lỗi, {v.get('warningCount', 0)} cảnh báo")
lint = d.get("lint") or {}
for f in (lint.get("findings") or []):
    if f.get("severity") == "error" or f.get("code") not in ("nested_structure_needs_subcomposition", "timeline_track_too_dense", "composition_file_too_large"):
        print("  lint", f.get("severity"), f.get("code"), "·", str(f.get("message", ""))[:160])
PY
  OUT=renders/draft-$(date +%H%M%S).mp4; Q=draft  # tên mới mỗi lần: trình phát không giữ bản cũ
else
  OUT=renders/$NAME.mp4; Q=delivery
fi

echo "== render $Q"
start=$(date +%s)
$HF render --quality $Q --output $OUT > qa/render.log 2>&1 || { echo "!! render lỗi:"; grep -E "Failed|Error|error:" qa/render.log | tail -5; exit 1; }
grep -E "GSAP target .+ not found" qa/render.log | sort -u | head -5
grep -A1 "^◇  /" qa/render.log | tail -1
echo "render mất $(( $(date +%s) - start )) s"

echo "== đo $OUT"
ffprobe -v error -show_entries stream=codec_type,width,height,r_frame_rate:format=duration -of compact $OUT
want=$(python3 -c "import json;print(json.load(open('timeline.json'))['duration'])")
got=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $OUT)
python3 -c "w=$want;g=$got;print(f'thời lượng: muốn {w:.2f}s, ra {g:.2f}s', 'OK' if abs(w-g)<0.25 else '!! LỆCH')"
ffmpeg -hide_banner -nostats -i $OUT -af ebur128=peak=true -f null - 2>&1 | grep -E "^\s+(I|Peak):" | tail -2  # I = LUFS tổng, mục tiêu −16…−14
if [[ $MODE == draft ]]; then
  # Mỗi giây một khung — 8 khung lấy mẫu từng bỏ sót chồng chéo. Dọc: cắt bỏ vùng trống trên/dưới.
  rm -rf qa/frames; mkdir -p qa/frames
  FMT=$(python3 -c "import json;print(json.load(open('video.json')).get('format','vertical'))")
  if [[ $FMT == wide ]]; then VF="fps=1,scale=384:-1"; COLS=5; else VF="fps=1,crop=1080:1150:0:200,scale=216:-1"; COLS=7; fi
  ffmpeg -loglevel error -i $OUT -vf "$VF" qa/frames/f%03d.png
  n=$(ls qa/frames | wc -l | tr -d ' '); rows=$(( (n + COLS - 1) / COLS ))
  ffmpeg -loglevel error -y -pattern_type glob -i "qa/frames/f*.png" -filter_complex "tile=${COLS}x$rows" qa/sheet.png
  echo "khung hình: $DIR/qa/sheet.png ($n khung, mỗi giây một khung — chỉ để xem nhịp, KHÔNG để kết luận sạch)"
  echo "== khung nhịp full-size"; python3 $HERE/beats.py $DIR $OUT
fi
echo "xem: open $DIR/$OUT"
