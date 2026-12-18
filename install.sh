#!/bin/zsh
# install.sh — nối brain cho máy này theo cách BRAIN-ONLY (từ 2026-11-10):
# brain KHÔNG cài vào ~/.claude, ~/.codex, ~/.agents. Phiên có brain mở bằng `claude-brain` (Claude) / `codex-brain`
# (Codex) từ repo nào cũng được — gốc phiên là brain, repo đang đứng thêm vào bằng --add-dir
# (tools/brain-shell.zsh). Gõ `claude`/`codex` trơn là phiên sạch. Mọi thứ còn lại brain tự cấp ở cấp
# dự án, đã commit: .claude/rules/, .claude/settings.json, .agents/skills/,
# AGENTS.md (nguồn luật duy nhất, CLAUDE.md import nó). Chạy: zsh <repo>/install.sh — chạy lại bao lần cũng được.
set -e
setopt null_glob
SRC=${0:A:h}
# SRC_TILDE đi vào lệnh shell (~/.zshrc, lệnh in ra để chép) nên phải quote: clone vào thư mục có dấu cách
# mà ghi trần thì `source` cắt đôi đường dẫn và claude-brain không có (đo 11/11/2026).
case "$SRC" in
  "$HOME"/*) SRC_TILDE="~/${(q)${SRC#$HOME/}}" ;;
  *)         SRC_TILDE=${(q)SRC} ;;
esac

# 1. claude-brain/codex-brain — dòng DUY NHẤT ngoài brain: source tools/brain-shell.zsh trong ~/.zshrc. File đó tự đặt
#    BRAIN_ROOT (Codex không expand ${CLAUDE_PROJECT_DIR}, skill dùng biến này thay thế).
line="source $SRC_TILDE/tools/brain-shell.zsh   # claude-brain/codex-brain: phiên Claude/Codex gốc ở brain"
if grep -qF 'tools/brain-shell.zsh' "$HOME/.zshrc" 2>/dev/null; then
  echo "~/.zshrc đã source brain-shell.zsh"
else
  printf '\n%s\n' "$line" >> "$HOME/.zshrc"; echo "thêm vào ~/.zshrc: $line (mở shell mới để có claude-brain/codex-brain)"
fi

# 2. Phiên trơn KHÔNG tự ghi auto memory ra kho riêng ngoài brain (chủ brain chốt 2026-11-10). Brain
#    bật lại cho chính nó ở .claude/settings.json (autoMemoryEnabled + autoMemoryDirectory). Có cả
#    settings của ~/.claude lẫn của CLAUDE_CONFIG_DIR (profile Orca là một file riêng).
#    jq cũng là thứ get-keys cần — máy mới thiếu thì cài luôn, đừng để cả bước settings lặng lẽ bị bỏ.
command -v jq >/dev/null 2>&1 || { command -v brew >/dev/null 2>&1 && brew install jq || true; }
if ! command -v jq >/dev/null 2>&1; then
  echo "bỏ qua settings: thiếu jq (brew install jq). Đặt tay \"autoMemoryEnabled\": false ở ~/.claude/settings.json,"
  echo "  và \"autoMemoryDirectory\": \"$SRC/memory\" ở $SRC/.claude/settings.local.json"
else
  # Mảng, không phải chuỗi: đường dẫn profile Orca có dấu cách ("Application Support").
  sts=("$HOME/.claude/settings.json"); [[ -n ${CLAUDE_CONFIG_DIR:-} ]] && sts+=("$CLAUDE_CONFIG_DIR/settings.json")
  for st in "${(u)sts[@]}"; do
    if [ ! -f "$st" ]; then
      mkdir -p "${st:h}"; printf '{\n  "autoMemoryEnabled": false\n}\n' > "$st"; echo "tạo $st (autoMemoryEnabled: false)"
    elif jq -e '.autoMemoryEnabled == false and (has("autoMemoryDirectory") | not)' "$st" >/dev/null; then
      echo "$st: auto memory phiên trơn đã tắt"
    else
      cp "$st" "$st.bak-brain"
      jq 'del(.autoMemoryDirectory) | .autoMemoryEnabled = false' "$st" > "$st.tmp" && mv "$st.tmp" "$st"
      echo "$st: autoMemoryEnabled=false, bỏ autoMemoryDirectory (sao lưu: $st.bak-brain)"
    fi
  done
  # 2b. Memory của brain theo ĐÚNG chỗ clone trên máy này. Giá trị commit ở .claude/settings.json chỉ đúng khi
  #     clone vào ~/Workspaces/MyOwnBrain, và autoMemoryDirectory không nhận đường dẫn tương đối (đo 11/11/2026,
  #     Claude Code 2.1.322: "./memory" lẫn "memory" lặng lẽ rơi về kho mặc định ~/.claude/projects/…/memory).
  #     Nên ghi đường dẫn tuyệt đối vào .claude/settings.local.json — gitignore, đè settings.json, mỗi máy một bản.
  sl="$SRC/.claude/settings.local.json"
  [ -f "$sl" ] || echo '{}' > "$sl"
  if jq -e --arg d "$SRC/memory" '.autoMemoryEnabled == true and .autoMemoryDirectory == $d' "$sl" >/dev/null; then
    echo "$sl: memory của brain đã trỏ $SRC/memory"
  else
    jq --arg d "$SRC/memory" '.autoMemoryEnabled = true | .autoMemoryDirectory = $d' "$sl" > "$sl.tmp" && mv "$sl.tmp" "$sl"
    echo "$sl: autoMemoryDirectory=$SRC/memory"
  fi
fi

# 3. get-keys vào PATH — script nằm trong private/ (có trong git), kho keys.json thì không đi theo clone:
#    dựng theo private/README.md.
mkdir -p "$HOME/.local/bin"
ln -sfn "$SRC/private/get-keys" "$HOME/.local/bin/get-keys"
echo "~/.local/bin/get-keys -> $SRC/private/get-keys"
[ -e "$SRC/private/keys.json" ] || echo "thiếu private/keys.json: dựng theo private/README.md"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "  ⚠️  ~/.local/bin chưa nằm trong PATH" ;; esac

# 4. Script của skill phải chạy được (git giữ bit exec, nhưng clone bằng zip thì không)
# Chỉ script, KHÔNG phải mọi file trong tools/ — file dữ liệu (vd .json) mà gắn bit thực thi
# cho nó không hỏng gì nhưng mỗi lần chạy install.sh lại đẻ một diff giả trong `git status`.
chmod +x "$SRC"/.claude/skills/brain-*/scripts/* "$SRC"/tools/*.sh "$SRC"/private/get-keys 2>/dev/null || true

# 5. playwright-cli — config toàn cục là symlink tới bản gốc duy nhất $SRC/.playwright/cli.config.json
#    (cũng là config project khi cwd là brain). Máy có config riêng thì THAY luôn, không sao lưu (anh chốt
#    18/12/2026): mọi máy một config.
mkdir -p "$HOME/.playwright/out"
pw="$HOME/.playwright/cli.config.json"
if [ -L "$pw" ] && [ "${pw:A}" = "$SRC/.playwright/cli.config.json" ]; then
  echo "~/.playwright/cli.config.json đã trỏ vào brain"
else
  { [ -e "$pw" ] || [ -L "$pw" ]; } && echo "thay ~/.playwright/cli.config.json cũ của máy (không sao lưu)"
  ln -sfn "$SRC/.playwright/cli.config.json" "$pw"; echo "~/.playwright/cli.config.json -> $SRC/.playwright/cli.config.json"
fi
#    Config bắt buộc channel chrome-for-testing: thiếu bản CfT đúng theo version CLI thì `open` lỗi. Có CLI thì tự
#    cài (đã có thì xong ngay, không tải lại); chưa có CLI thì chỉ nhắc — Playwright là tuỳ chọn.
if command -v playwright-cli >/dev/null 2>&1; then
  if playwright-cli install-browser chromium >/dev/null 2>&1; then echo "Chrome for Testing: sẵn sàng"
  else echo "  ⚠️  cài Chrome for Testing lỗi — chạy tay: playwright-cli install-browser chromium"; fi
else
  echo "chưa có playwright-cli (chỉ cần khi test UI): npm i -g @playwright/cli, rồi chạy lại install.sh"
fi

# 6. Auto-sync (tools/brain-sync.sh) KHÔNG tự cài: nó tự commit + push mọi thay đổi từ máy này mỗi giờ — chủ máy
#    quyết. Chưa cài thì commit ở máy này nằm lại local (đo 11/11/2026: máy thứ hai ahead 3 mà tưởng đã lên remote).
[ -f "$HOME/Library/LaunchAgents/com.truongnd1.brain-sync.plist" ] \
  || echo "  ⚠️  chưa bật auto-sync: commit ở máy này không tự lên remote. Bật: bash $SRC_TILDE/tools/brain-sync.sh install"

echo "xong. Mở shell mới, rồi đứng ở repo nào cũng gõ: claude-brain (Claude) · codex-brain (Codex). Mở lại phiên cũ: claude-brain --resume."
echo "  Codex — skill + AGENTS: (cd $SRC_TILDE && codex debug prompt-input | grep -c 'Memory của chủ brain')   (≥1 = vào prompt)"
