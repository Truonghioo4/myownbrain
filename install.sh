#!/bin/zsh
# install.sh — nối brain cho máy này theo cách BRAIN-ONLY (2026-11-10, tickets/MyOwnBrain/BRAIN-ONLY):
# brain KHÔNG cài vào ~/.claude, ~/.codex, ~/.agents. Phiên có brain mở bằng `claude-brain` (Claude) / `codex-brain`
# (Codex) từ repo nào cũng được — gốc phiên là brain, repo đang đứng thêm vào bằng --add-dir
# (tools/brain-shell.zsh). Gõ `claude`/`codex` trơn là phiên sạch. Mọi thứ còn lại brain tự cấp ở cấp
# dự án, đã commit: .claude/rules -> ../rules, .claude/settings.json, .agents/skills/,
# AGENTS.md (viết tay). Chạy: zsh <repo>/install.sh — chạy lại bao lần cũng được.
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
#    jq cũng là thứ get-secret cần — máy mới thiếu thì cài luôn, đừng để cả bước settings lặng lẽ bị bỏ.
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

# 3. Dọn bản cài toàn cục cũ (trước BRAIN-ONLY). Sót lại là nạp hai lần trong phiên claude-brain/codex-brain, và phiên
#    trơn vẫn dính brain. Chỉ gỡ thứ trỏ vào CHÍNH repo này; thư mục thật và thứ của chủ khác không đụng.
#    Link chết (đích đã dời, vd rules/ → .claude/rules ngày 10/11) thì ${l:A} trả lại chính link, không
#    khớp $SRC — so thêm đích đọc bằng readlink (đo 11/11 trên máy thứ hai: ~/.claude/rules sót lại).
for l in "$HOME/.claude/skills/brain" "$HOME/.claude/rules"; do
  [ -L "$l" ] || continue
  lt=$(readlink "$l"); [[ $lt == /* ]] || lt=${l:h}/$lt; lt=${lt:a}
  if [[ ${l:A} == $SRC || ${l:A} == $SRC/* || $lt == $SRC || $lt == $SRC/* ]]; then rm "$l"; echo "gỡ link cũ $l"; fi
done
for l in "$HOME"/.agents/skills/brain-*; do
  if [ -L "$l" ] && { [ ! -e "$l" ] || [[ ${l:A} == $SRC/* ]]; }; then rm "$l"; echo "gỡ link cũ $l"; fi
done
#    Hook brain đăng ký cũ trong hooks.json cá nhân. Bản cũ luôn NỐI vào cuối mỗi sự kiện, nên gỡ không
#    làm lệch chỉ số của hook chủ khác (trust của Codex khoá theo chỉ số <file>:<event>:<i>:<j>).
if command -v jq >/dev/null 2>&1; then
  hjs=("$HOME/.codex/hooks.json"); [[ -n ${CODEX_HOME:-} ]] && hjs+=("$CODEX_HOME/hooks.json")
  for hj in "${(u)hjs[@]}"; do
    [ -f "$hj" ] && grep -qF "$SRC/hooks/" "$hj" || continue
    cp "$hj" "$hj.bak-brain"
    jq --arg p "$SRC/hooks/" '.hooks |= (with_entries(.value |= map(select(((.hooks // []) | map(.command // "") | map(contains($p)) | any) | not))) | with_entries(select(.value | length > 0)))' \
      "$hj" > "$hj.tmp" && mv "$hj.tmp" "$hj"
    echo "gỡ hook brain cũ khỏi $hj (sao lưu: $hj.bak-brain)"
  done
fi
if grep -qxF "export BRAIN_ROOT=\"$SRC\"" "$HOME/.zshenv" 2>/dev/null; then
  sed -i '' "\|^export BRAIN_ROOT=\"$SRC\"\$|d" "$HOME/.zshenv"; echo "gỡ BRAIN_ROOT khỏi ~/.zshenv (brain-shell.zsh đặt)"
fi
CFG="$HOME/.codex/config.toml"
if [ -f "$CFG" ] && grep -q '# >>> brain:rules' "$CFG" 2>/dev/null; then
  cp "$CFG" "$CFG.bak-brain"
  awk '/^# >>> brain:.claude/rules/{s=1} !s{print} /^# <<< brain:.claude/rules/{s=0}' "$CFG" > "$CFG.tmp" && mv "$CFG.tmp" "$CFG"
  echo "gỡ khối brain-rules khỏi $CFG (bản cài rất cũ ghi nhầm vào config.toml)"
fi



# 4. Script của skill phải chạy được (git giữ bit exec, nhưng clone bằng zip thì không)
# Chỉ script, KHÔNG phải mọi file trong tools/ — file dữ liệu (vd .json) mà gắn bit thực thi
# cho nó không hỏng gì nhưng mỗi lần chạy install.sh lại đẻ một diff giả trong `git status`.
chmod +x "$SRC"/.claude/skills/brain-*/scripts/* "$SRC"/tools/*.sh 2>/dev/null || true

# 5. playwright-cli — config global, KHÔNG ghi đè file đang dùng.
#    Đường dẫn trong config phải TUYỆT ĐỐI: CLI resolve theo cwd chứ không theo file config,
#    ghi tương đối là chạy ở thư mục khác sẽ trỏ sai chỗ mà không báo lỗi.
mkdir -p "$HOME/.playwright/out"
if [ ! -e "$HOME/.playwright/cli.config.json" ]; then
  sed "s|__BRAIN_ROOT__|$SRC|g" "$SRC/.claude/skills/brain-playwright/cli.config.json" > "$HOME/.playwright/cli.config.json"
  chmod 600 "$HOME/.playwright/cli.config.json"
  echo "tạo ~/.playwright/cli.config.json (storageState → $SRC/vault/auth.json)"
fi
[ -e "$SRC/vault/auth.json" ] || echo "thiếu vault/auth.json: đăng nhập tay rồi 'playwright-cli state-save' (.claude/skills/brain-playwright/references/auth-state.md)"

# 7. Auto-sync (tools/brain-sync.sh) KHÔNG tự cài: nó tự commit + push mọi thay đổi từ máy này mỗi giờ — chủ máy
#    quyết. Chưa cài thì commit ở máy này nằm lại local (đo 11/11/2026: máy thứ hai ahead 3 mà tưởng đã lên remote).
[ -f "$HOME/Library/LaunchAgents/com.truongnd1.brain-sync.plist" ] \
  || echo "  ⚠️  chưa bật auto-sync: commit ở máy này không tự lên remote. Bật: bash $SRC_TILDE/tools/brain-sync.sh install"

echo "xong. Mở shell mới, rồi đứng ở repo nào cũng gõ: claude-brain (Claude) · codex-brain (Codex). Mở lại phiên cũ: claude-brain --resume."
echo "  Codex — skill + AGENTS: (cd $SRC_TILDE && codex debug prompt-input | grep -c 'Memory của chủ brain')   (≥1 = vào prompt)"
