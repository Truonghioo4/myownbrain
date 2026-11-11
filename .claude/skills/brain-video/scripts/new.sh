#!/bin/zsh
# Tạo thư mục video mới từ template.
# Dùng: zsh new.sh "<topic>" [vi|en] [vertical|wide]
#   vertical (mặc định): 1080×1920 cho Shorts/TikTok/Reels · wide: 1920×1080 cho YouTube (ngôn ngữ hình Sydexa)
# In ra đường dẫn thư mục video (dòng cuối stdout).
set -euo pipefail

TOPIC=${1:?thiếu topic}
LANG_=${2:-vi}
FORMAT=${3:-vertical}
[[ $LANG_ == vi || $LANG_ == en ]] || { echo "lang phải là vi hoặc en" >&2; exit 2; }
[[ $FORMAT == vertical || $FORMAT == wide ]] || { echo "format phải là vertical hoặc wide" >&2; exit 2; }

HERE=${0:A:h}
SKILL=${HERE:h}
VIDEOS_ROOT=${VIDEO_ROOT:-$HOME/Workspaces/hyperframes-videos/videos}
BRAND=${VIDEO_BRAND:-$HOME/Workspaces/hyperframes-videos/brand}

[[ -f $BRAND/voice.json ]] || { echo "thiếu $BRAND/voice.json (cấu hình giọng)" >&2; exit 3; }

SLUG=$(python3 - "$TOPIC" <<'EOF'
import sys, unicodedata, re
s = unicodedata.normalize('NFD', sys.argv[1]).replace('đ', 'd').replace('Đ', 'D')
s = ''.join(c for c in s if unicodedata.category(c) != 'Mn').lower()
s = re.sub(r'[^a-z0-9]+', '-', s).strip('-')
print(s[:48].rstrip('-') or 'video')
EOF
)
SUFFIX=$LANG_; [[ $FORMAT == wide ]] && SUFFIX=$LANG_-wide
DIR=$VIDEOS_ROOT/$(date +%Y-%m-%d)-$SLUG-$SUFFIX
TPL=$SKILL/template/index.html; [[ $FORMAT == wide ]] && TPL=$SKILL/template/index-wide.html
[[ -e $DIR ]] && { echo "đã có $DIR — dùng thư mục đó hoặc xoá đi" >&2; exit 4; }

mkdir -p $DIR/assets $DIR/audio/lines $DIR/renders $DIR/qa
cp -R $SKILL/template/assets/fonts $DIR/assets/fonts
cp -R $SKILL/template/assets/sfx $DIR/assets/sfx
cp $BRAND/voice.json $DIR/voice.json
[[ -d $BRAND/voices ]] && cp -R $BRAND/voices $DIR/assets/voices

# Inline @font-face vào index.html (lint đòi @font-face nằm trong file dùng font).
python3 - "$TPL" "$DIR/assets/fonts/fonts.css" "$DIR/index.html" <<'EOF'
import sys, re
tpl, css, out = sys.argv[1:4]
html = open(tpl, encoding='utf-8').read()
faces = open(css, encoding='utf-8').read().strip()
html = re.sub(r'(/\* FONTS:BEGIN[^*]*\*/)(.*?)(/\* FONTS:END \*/)',
              lambda m: m.group(1) + '\n' + faces + '\n      ' + m.group(3), html, flags=re.S)
open(out, 'w', encoding='utf-8').write(html)
EOF
[[ $LANG_ == en ]] && sed -i '' 's/<html lang="vi">/<html lang="en">/' $DIR/index.html

python3 - "$DIR/video.json" "$TOPIC" "$SLUG" "$LANG_" "$FORMAT" <<'EOF'
import sys, json, datetime
path, topic, slug, lang, fmt = sys.argv[1:6]
json.dump({"topic": topic, "slug": slug, "lang": lang, "format": fmt,
           "created": datetime.date.today().isoformat(),
           "status": "script", "gates": {}}, open(path, 'w'), ensure_ascii=False, indent=2)
EOF

cat > $DIR/SCRIPT.md <<'EOF'
# Kịch bản — mỗi dòng `sNN | câu thoại`. Chỉ các dòng bắt đầu bằng `s` + số được đọc.
# Văn bản đọc phải viết theo cách đọc (số, ký hiệu viết ra chữ). Phụ đề lấy từ cột `| caption:` nếu có.
EOF

echo $DIR
