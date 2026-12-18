#!/bin/bash
# brain-sync.sh — commit + đẩy brain lên GitHub (origin, từ 14/12/2026); LaunchAgent gọi 1 tiếng một lần.
#
# Dùng:  bash tools/brain-sync.sh            chạy một lượt
#        bash tools/brain-sync.sh install    cài / cài lại LaunchAgent com.truongnd1.brain-sync
# Log:   ~/Library/Logs/brain-sync.log, một dòng mỗi lượt. Việc cần người xử lý → notification macOS.
# Cần:   git (credential osxkeychain), zsh cho tools/memory-format.sh. Không đọc secret nào.
# Bash thay vì Bun: launchd không có PATH của shell, script chỉ gọi git.
#
# Khuôn theo một prompt mẫu (04/11/2026), chỉnh cho brain này:
# - Nhánh master. Không thêm ignore — .gitignore của brain đã quyết thứ gì lên git.
# - Pattern secret chép từ scan-leaks.ts của skill audit-sessions (đã gỡ 18/12/2026); `sk-` trần của prompt khớp cả "task-".
# - File dính secret, sai khuôn (`format.sh`) hay quá 20MB: giữ ở máy, commit phần còn lại. File giữ là nửa
#   của cặp đổi tên → giữ cả cặp; chạm memory/ → giữ cả cụm memory/ (kèm nửa ngoài của cặp vượt biên).
# - Phiên khác đang rebase/merge/stage dở: bỏ lượt, không abort hộ.
# - Conflict: giữ bản máy này, bản remote lưu cạnh thành <file>.conflict-<host>-<giờ>.bak.
set -u
export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
export GIT_TERMINAL_PROMPT=0 GIT_HTTP_LOW_SPEED_LIMIT=1000 GIT_HTTP_LOW_SPEED_TIME=60

SELF=$(cd "$(dirname "$0")" && pwd)/$(basename "$0")
BRAIN_DIR=${BRAIN_DIR:-$(cd "$(dirname "$0")/.." && pwd)}
BRANCH=${BRANCH:-master}
REMOTE=${REMOTE:-origin}
LOG=${BRAIN_SYNC_LOG:-$HOME/Library/Logs/brain-sync.log}
LOCK=${BRAIN_SYNC_LOCK:-/tmp/brain-sync-$(id -u).lock}
FAILS=${BRAIN_SYNC_FAILS:-$HOME/.local/state/brain-sync.fails}
LABEL=com.truongnd1.brain-sync
HOST=$(scutil --get LocalHostName 2>/dev/null || hostname -s)
NOW=$(date '+%Y-%m-%d %H:%M')
TS=$(date '+%Y%m%d-%H%M')

log() {
  mkdir -p "$(dirname "$LOG")"
  printf '%s %s %s\n' "$NOW" "$1" "$2" >> "$LOG"
  if [ "$(stat -f %z "$LOG")" -gt 1048576 ]; then tail -c 524288 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"; fi
}
notify() {
  log notify "$1"
  [ "${BRAIN_SYNC_NOTIFY:-1}" = 1 ] || return 0
  osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "brain-sync"' \
    -e 'end run' "$1" >/dev/null 2>&1
}
# Lượt không đẩy được. Báo ở lượt thứ 2 liên tiếp (~2 tiếng, trước mốc 3 tiếng chủ brain đo), rồi cứ 6 tiếng.
stall() {
  local c=$(( $(cat "$FAILS" 2>/dev/null || echo 0) + 1 ))
  mkdir -p "$(dirname "$FAILS")"; echo "$c" > "$FAILS"
  log stall "$1 (lượt thứ $c liên tiếp chưa đẩy)"
  if [ $((c % 6)) -eq 2 ]; then notify "brain chưa đẩy được $c lượt liên tiếp: $1"; fi
}

if [ "${1:-}" = install ]; then
  P=$HOME/Library/LaunchAgents/$LABEL.plist
  mkdir -p "$(dirname "$P")" "$(dirname "$LOG")"
  cat > "$P" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$SELF</string></array>
  <key>StartInterval</key><integer>3600</integer>
  <key>RunAtLoad</key><true/>
  <key>ProcessType</key><string>Background</string>
  <key>StandardOutPath</key><string>$HOME/Library/Logs/brain-sync.out.log</string>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/brain-sync.out.log</string>
</dict>
</plist>
EOF
  launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
  launchctl bootstrap "gui/$(id -u)" "$P" || exit 1
  echo "đã nạp $LABEL: chạy một lượt ngay, rồi 1 tiếng một lần — log ở $LOG"
  exit 0
fi

cd "$BRAIN_DIR" || { log FAIL "không vào được $BRAIN_DIR"; exit 1; }
if ! mkdir "$LOCK" 2>/dev/null; then
  if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +25 2>/dev/null)" ]; then rm -rf "$LOCK"; mkdir "$LOCK" || exit 0
  else log skip "lượt trước chưa xong"; exit 0; fi
fi
trap 'rm -rf "$LOCK"' EXIT

G=$(git rev-parse --absolute-git-dir) || { log FAIL "$BRAIN_DIR không phải git repo"; exit 1; }
for m in rebase-merge rebase-apply MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD index.lock; do
  if [ -e "$G/$m" ]; then stall "repo đang dở thao tác git khác ($m)"; exit 0; fi
done
# Chỗ park() cất bản máy của file đang giữ trong lúc merge; còn sót = lượt trước chết giữa chừng.
KEEP=$G/brain-sync-keep
if [ -e "$KEEP" ]; then stall "lượt trước dừng giữa lúc cất file đang giữ — bản máy ở $KEEP/m: gộp tay với cây hiện tại (có thể đã có bản remote), đừng chép đè, rồi xoá $KEEP"; exit 0; fi
B=$(git symbolic-ref --short -q HEAD)
if [ "$B" != "$BRANCH" ]; then stall "đang ở nhánh '${B:-detached}', không phải $BRANCH"; exit 0; fi
# Có thứ đã stage trước khi lượt này chạy = phiên khác đang commit dở. Stage cũ hơn 10 phút coi là bỏ quên.
if ! git diff --cached --quiet && [ $(( $(date +%s) - $(stat -f %m "$G/index") )) -lt 600 ]; then
  stall "có file đang stage dở, chờ phiên kia commit"; exit 0
fi

git add -A || { stall "git add lỗi"; exit 1; }
cat > "$LOCK/patterns" <<'EOF'
xox[abprs]-[A-Za-z0-9-]{10,}
xoxe(\.xoxp|-)[A-Za-z0-9-]{20,}
(^|[^A-Za-z0-9])(AKIA|ASIA)[0-9A-Z]{16}
(^|[^A-Za-z0-9_-])AIza[0-9A-Za-z_-]{35}
GOCSPX-[A-Za-z0-9_-]{20,}
(^|[^A-Za-z0-9_-])sk-(ant-|proj-)?[A-Za-z0-9_-]{20,}
(^|[^A-Za-z0-9_-])sk_(test|live)_[A-Za-z0-9]{20,}
(^|[^A-Za-z0-9_])(ghp|gho|ghs|ghu|ghr)_[A-Za-z0-9]{30,}
github_pat_[A-Za-z0-9_]{22,}
glpat-[A-Za-z0-9_-]{20,}
(^|[^A-Za-z0-9_-])agt_[A-Za-z0-9_-]{20,}
shp(at|ss|ca|pa)_[a-fA-F0-9]{32}
-----BEGIN ((RSA|EC|OPENSSH|PGP) )?PRIVATE KEY-----
(secret|password|token|api[_-]?key)["']?[[:space:]]*[=:][[:space:]]*["'][A-Za-z0-9+/=_-]{32,}
--[A-Za-z_-]*(secret|password|token|api[_-]?key)[=[:space:]]+["']?[A-Za-z0-9+/=_-]{32,}
EOF
FMT=$BRAIN_DIR/tools/memory-format.sh
held=""; memheld=""
# Giữ cả hai nửa của cặp đổi tên: giữ mỗi tên mới thì lệnh xoá tên cũ vẫn đẩy, remote mất file.
# Chạm memory/ (tên mới hay tên cũ) thì đánh dấu giữ cả cụm — làm sau vòng lặp, dưới đây.
hold() {
  local p
  git reset -q -- "$1" ${3:+"$3"}
  for p in "$1" "${3:-}"; do case $p in memory/*) memheld=1 ;; esac; done
  held="$held $1 ($2);"
}
# -M tường minh: máy đặt diff.renames=false thì cặp bị tách, quay lại lỗi trên.
git diff --cached --name-status -z -M --diff-filter=ACMR > "$LOCK/staged"
while IFS= read -r -d '' st; do
  old=""; case $st in R*) IFS= read -r -d '' old ;; esac
  IFS= read -r -d '' f || break
  [ -f "$f" ] || continue
  if [ "$(stat -f %z "$f")" -gt 20971520 ]; then hold "$f" "quá 20MB" "$old"; continue; fi
  if git diff --cached -U0 --no-color -- "$f" | grep '^+' | grep -v '^+++' | grep -q -E -f "$LOCK/patterns"; then
    hold "$f" "giống secret" "$old"; continue
  fi
  case $f in
    memory/*.md)
      if [ -f "$FMT" ] && ! zsh "$FMT" "$BRAIN_DIR" "$BRAIN_DIR/$f" >/dev/null 2>&1; then hold "$f" "sai khuôn" "$old"; fi ;;
  esac
done < "$LOCK/staged"
# Cụm memory/: MEMORY.md hay lệnh xoá lên một mình là con trỏ treo. Reset theo pathspec không biết cặp, nên đọc
# lại danh sách còn cặp: cặp vượt biên (một đầu trong memory/) cũng bỏ stage nửa ngoài, không thì nửa đó đẩy một mình.
if [ -n "$memheld" ]; then
  git reset -q -- memory/
  while IFS= read -r -d '' st; do
    old=""; case $st in R*) IFS= read -r -d '' old ;; esac
    IFS= read -r -d '' f || break
    case $old in memory/*) git reset -q -- "$f" ;; esac
    case $f in memory/*) if [ -n "$old" ]; then git reset -q -- "$old"; fi ;; esac
  done < "$LOCK/staged"
fi
if [ -n "$held" ]; then notify "giữ ở máy, chưa đẩy:$held${memheld:+ — cả memory/ chờ theo tới khi sửa xong}"; fi

n=$(git diff --cached --name-only | wc -l | tr -d ' ')
if [ "$n" -gt 0 ] && ! git commit -q -m "chore(sync): auto-sync $HOST $NOW" > "$LOCK/err" 2>&1; then
  git reset -q
  notify "commit lỗi: $(grep -m1 . "$LOCK/err")"; stall "commit lỗi"; exit 1
fi

# 0 = xong · 2 = fetch lỗi (mạng, credential) · 3 = merge không tự gỡ được
CONFLICTS=0
PARKED=""
merge_remote() {
  git fetch -q "$REMOTE" "$BRANCH" 2> "$LOCK/err" || return 2
  git merge-base --is-ancestor "$REMOTE/$BRANCH" HEAD && return 0
  local r
  park; merge_now; r=$?; unpark
  return $r
}
merge_now() {
  git merge -q --no-edit "$REMOTE/$BRANCH" > /dev/null 2>&1 && return 0
  git diff --name-only -z --diff-filter=U > "$LOCK/unmerged"
  if [ ! -f "$G/MERGE_HEAD" ] || [ ! -s "$LOCK/unmerged" ]; then git merge --abort 2>/dev/null; return 3; fi
  local f st k=0
  while IFS= read -r -d '' f; do
    st=$(git ls-files -u -- "$f" | awk '{print $3}' | sort -u | tr -d '\n')
    case $st in
      *2*3*) git checkout -q --ours -- "$f"
             git show ":3:$f" > "$f.conflict-$HOST-$TS.bak"
             git add -- "$f" "$f.conflict-$HOST-$TS.bak" ;;
      *2*)   git add -- "$f" ;;                                      # remote xoá, máy này sửa → giữ
      *3*)   git checkout -q --theirs -- "$f"; git add -- "$f" ;;   # máy này xoá, remote sửa → giữ
    esac
    k=$((k + 1))
  done < "$LOCK/unmerged"
  # --no-verify: nội dung từ remote; để hook chặn thì merge kẹt lại giữa chừng.
  git commit -q --no-verify -m "chore(sync): merge giữ cả hai bản ($k file)" > /dev/null 2>&1 \
    || { git merge --abort; return 3; }
  CONFLICTS=$((CONFLICTS + k))
}

# File đang giữ (chưa commit) mà remote cũng đổi thì git merge từ chối chạy — lượt nào cũng kẹt.
# park cất bản máy của đúng các path đó vào $KEEP rồi trả chúng về HEAD; unpark gộp ba bản vào cây.
# Không dùng git stash: refs/stash chung mọi worktree (rules §4). $KEEP nằm ngoài $LOCK để chết giữa
# chừng vẫn còn bản máy.
park() {
  local f
  PRE=$(git rev-parse HEAD); mkdir -p "$KEEP/m"; : > "$KEEP/list"
  { git diff --name-only -z --no-renames HEAD; git ls-files -z -o --exclude-standard; } > "$LOCK/dirty"
  while IFS= read -r -d '' f; do
    git --literal-pathspecs diff --quiet "HEAD...$REMOTE/$BRANCH" -- "$f" && continue
    # Cất hỏng (đĩa đầy…) thì không park path đó: merge từ chối → stall, bản máy còn nguyên trên cây.
    if [ -e "$f" ]; then mkdir -p "$KEEP/m/$(dirname "$f")" && cp -p "$f" "$KEEP/m/$f" || continue; fi
    printf '%s\0' "$f" >> "$KEEP/list" || continue
    if git cat-file -e "HEAD:$f" 2>/dev/null; then git --literal-pathspecs checkout -q HEAD -- "$f"; else rm -f "$f"; fi
  done < "$LOCK/dirty"
}
# Cùng luật với conflict của merge: sửa-sửa không tự gộp được → bản máy là file chính, bản remote ra
# .bak · remote xoá, máy sửa → giữ bản máy · máy xoá, remote sửa → giữ bản remote. Merge bị huỷ thì
# cây đang là PRE nên phép gộp trả lại đúng bản máy.
unpark() {
  local f c bad="" m=$KEEP/m o=$KEEP/o
  while IFS= read -r -d '' f; do
    c=""
    git show "$PRE:$f" > "$o" 2>/dev/null || : > "$o"
    if [ ! -e "$m/$f" ]; then
      if [ -e "$f" ] && ! cmp -s "$f" "$o"; then c="máy xoá, remote sửa → giữ bản remote"; else rm -f "$f"; fi
    elif [ ! -e "$f" ]; then
      { mkdir -p "$(dirname "$f")" && cp -p "$m/$f" "$f"; } || bad="$bad $m/$f;"
      if git cat-file -e "$PRE:$f" 2>/dev/null; then c="remote xoá, máy sửa → giữ bản máy"; fi
    elif git merge-file -q -p "$m/$f" "$o" "$f" > "$KEEP/r" 2>/dev/null; then
      cat "$KEEP/r" > "$f" || bad="$bad $m/$f;"
    else
      { cp "$f" "$f.conflict-$HOST-$TS.bak" && cp -p "$m/$f" "$f"; } || bad="$bad $m/$f;"
      c="giữ bản máy, bản remote ở $f.conflict-$HOST-$TS.bak"
    fi
    if [ -n "$c" ]; then PARKED="$PARKED $f ($c);"; fi
  done < "$KEEP/list"
  # Ghi trả lỗi (đĩa đầy…): bản máy có thể chỉ còn ở $KEEP — giữ nguyên nó, dừng lượt; lượt sau stall ở :89.
  if [ -n "$bad" ]; then
    notify "trả bản máy về cây lỗi — bản cất còn nguyên ở:$bad gộp tay với cây rồi xoá $KEEP"; stall "unpark lỗi"; exit 1
  fi
  rm -rf "$KEEP"
}

pushed=0
for try in 1 2 3; do
  merge_remote; r=$?
  if [ $r -eq 2 ]; then stall "fetch lỗi: $(grep -m1 . "$LOCK/err")"; exit 1; fi
  if [ $r -eq 3 ]; then notify "merge từ $REMOTE/$BRANCH không tự gỡ được, cần xử lý tay"; stall "merge lỗi"; exit 1; fi
  ahead=$(git rev-list --count "$REMOTE/$BRANCH..HEAD")
  [ "$ahead" -eq 0 ] && break
  if git push -q "$REMOTE" "HEAD:$BRANCH" 2> "$LOCK/err"; then pushed=$ahead; break; fi
  if [ $try -eq 3 ]; then stall "push lỗi: $(grep -m1 . "$LOCK/err")"; exit 1; fi
done

rm -f "$FAILS"
if [ -n "$PARKED" ]; then notify "file đang giữ đụng bản sửa của remote:$PARKED gộp tay rồi xoá .bak nếu có"; fi
if [ $CONFLICTS -gt 0 ]; then notify "conflict $CONFLICTS file, đã giữ bản máy này; bản sửa của remote (nếu có) ở *.conflict-$HOST-*.bak — gộp tay rồi xoá .bak"; fi
log ok "file=$n đẩy=$pushed conflict=$CONFLICTS${held:+ giữ=$(echo "$held" | tr -cd ';' | wc -c | tr -d ' ')}"
