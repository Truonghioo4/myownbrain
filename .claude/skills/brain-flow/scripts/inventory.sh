#!/bin/zsh
# inventory.sh — MÁY ĐẾM trước khi LLM phán. Bước 4 của `flow`, chạy TRƯỚC khi gọi qa-tester ∥ reviewer.
#
#   zsh inventory.sh <TICKET> <vòng> [--base <ref>]      # cwd = gốc worktree của ticket
#
# MyOwnBrain: 07/12/2026 đổi bố cục ticket sang tickets/<app>/<slug>/ + <worktree>/.run/ (70-decisions/2026-12-07-kho-ticket-tap-trung-trong-brain.md); v2: đọc lời khai ở .run/dev.md, ghi đè .run/inventory.md.
#
# VÌ SAO. Lesson L-1790659671: bốn vòng verify báo PASS trên một tính năng không chặn gì. Hai vai
# verify đọc cùng diff mà không ai *đếm* — đổi file nào ngoài lời khai, thêm TODO/.skip ở đâu, test
# tăng hay giảm. Những thứ đó máy đếm được, rẻ và không sai; để LLM tự dò là tốn context và dễ sót.
# Ý lấy từ `inventory.ts` của một plugin dev tham khảo (product-step4-verify): "máy đếm, LLM phán".
#
# NGUYÊN TẮC, đừng phá:
#   - KHÔNG chạy test/lint/build. Lệnh chạy mỗi repo một khác (DISABLE_V8_COMPILE_CACHE, cwd
#     của jest...) — đó là việc của qa-tester, có bài học đi kèm. Script này chỉ đọc git.
#   - KHÔNG đọc nội dung source ra stdout. Điều phối không tự đọc source (flow §Điều phối không chạm source); script in ra
#     số và path:line, bản đầy đủ nằm ở .run/inventory.md (ghi đè mỗi vòng) cho vai verify đọc.
#   - Không đếm được thì exit 2, KHÔNG BAO GIỜ exit 0 im lặng. "Không đo" không phải "sạch".
#
# Exit: 0 sạch · 1 có mục CẦN XEM · 2 dùng sai hoặc không đếm được.
emulate -L zsh
setopt null_glob pipe_fail

die() { print -u2 -r -- "inventory: $1"; exit 2 }

T=$1; N=$2; shift 2 2>/dev/null
[[ -n $T && $N == <-> ]] || die "cách dùng: zsh inventory.sh <TICKET> <vòng> [--base <ref>]"
BASE_REF=
while (( $# )); do
  case $1 in
    --base) BASE_REF=$2; shift 2 ;;
    *) die "tham số lạ: $1" ;;
  esac
done

# Repo đích = repo của cwd. Phiên `claude-brain` gốc ở brain có cwd là brain: khi cwd là brain hoặc không phải
# repo git thì lấy BRAIN_TARGET (tools/brain-shell.zsh đặt). cwd là repo khác brain thì cwd vẫn thắng.
ROOT=$(git rev-parse --show-toplevel 2>/dev/null)
if [[ ( -z $ROOT || ${ROOT:A} == ${0:A:h:h:h:h:h} ) && -n ${BRAIN_TARGET:-} ]]; then
  ROOT=$(git -C "$BRAIN_TARGET" rev-parse --show-toplevel 2>/dev/null)
fi
[[ -n $ROOT ]] || die "cwd không nằm trong repo git (và không có BRAIN_TARGET trỏ vào repo git)"
cd $ROOT
# Ticket dir nằm ở brain (<brain>/tickets/<app>/<slug>), không trong repo đích. Đường dẫn đó ghi ở DÒNG 2
# của marker docs/plans/.flow-active; dòng 1 là mã ticket và phải khớp $T. Đồ tạm (dev.md của dev,
# inventory) nằm ở Run dir = <gốc worktree>/.run/, không bao giờ commit.
MARK=$ROOT/docs/plans/.flow-active
[[ -f $MARK ]] || die "không có $MARK — ticket chưa bật flow, hoặc cwd sai repo"
[[ $(sed -n 1p $MARK) == $T ]] || die "marker đang giữ ticket '$(sed -n 1p $MARK)', không phải $T"
D=$(sed -n 2p $MARK)
[[ -n $D ]] || die "marker thiếu dòng 2 (Ticket dir) — bật lại cổng theo flow §Bước 0"
[[ -d $D ]] || die "không có $D — Ticket dir chưa được tạo"
RUN=$ROOT/.run
mkdir -p $RUN
OUT=$RUN/inventory.md

# --- base ------------------------------------------------------------------------------------
if [[ -z $BASE_REF ]]; then
  for c in origin/master origin/main master main; do
    git rev-parse -q --verify "$c^{commit}" >/dev/null && { BASE_REF=$c; break }
  done
fi
[[ -n $BASE_REF ]] || die "không dò được nhánh chính — truyền --base <ref>"
BASE=$(git merge-base HEAD "$BASE_REF" 2>/dev/null) || die "không có merge-base giữa HEAD và $BASE_REF"

EXC=(-- . ':(exclude)docs/plans' ':(exclude).run')
typeset -a SUM DETAIL
flag=0
ok()   { SUM+=("ok $1") }
warn() { SUM+=("CẦN XEM $1 → $2"); flag=1 }

# --- 1. commit trên nhánh --------------------------------------------------------------------
NC=$(git rev-list --count $BASE..HEAD)
if (( NC == 0 )); then warn "commit" "0 commit trên nhánh so với $BASE_REF — dev chưa commit gì"
else ok "commit ($NC so với $BASE_REF)"; fi
DETAIL+=("## Commit ($NC, base \`$BASE_REF\` = \`${BASE[1,10]}\`)" "" "${(@f)$(git log --oneline $BASE..HEAD)}" "")

# --- 2. thay đổi chưa commit (ngoài docs/plans, .run) ----------------------------------------------
DIRTY=("${(@f)$(git status --porcelain --untracked-files=all $EXC)}")
DIRTY=(${DIRTY:#})
if (( $#DIRTY )); then warn "chưa commit" "$#DIRTY file — dev bỏ sót (flow bước 6 sẽ trả về bước 3)"
else ok "chưa commit (0)"; fi
(( $#DIRTY )) && DETAIL+=("## Chưa commit" "" "${DIRTY[@]/#/    }" "")

# --- 3. file đổi so với lời khai của dev ----------------------------------------------------
CHANGED=("${(@f)$(git diff --name-only $BASE HEAD $EXC)}")
CHANGED=(${CHANGED:#})
# Lời khai = mọi mục `## Round` của .run/dev.md (theo phần: dev-<part>.md). Diff tính từ base nên lấy
# cả mục Round cũ; mục khác (Progress, Tasks) là kế hoạch, không phải lời khai.
DEVF=($RUN/dev.md(N) $RUN/dev-*.md(N))
DECL=
(( $#DEVF )) && DECL=$(awk '/^## / { on = /^## Round/ } on' $DEVF)
if [[ -z $DECL ]]; then
  warn "lời khai" "không có .run/dev.md (mục ## Round) để đối chiếu $#CHANGED file đã đổi"
else
  typeset -a UNDECL
  for f in $CHANGED; do print -r -- $DECL | grep -qF -- "$f" || UNDECL+=$f; done
  if (( $#UNDECL )); then warn "lời khai" "$#UNDECL/$#CHANGED file đổi mà không có trong mục ## Round của .run/dev.md"
  else ok "lời khai ($#CHANGED file, đều có trong mục ## Round của .run/dev.md)"; fi
  (( $#UNDECL )) && DETAIL+=("## Đổi mà dev không khai" "" "${UNDECL[@]/#/    }" "")
fi

# --- 4. dấu vết stub trên dòng THÊM MỚI -------------------------------------------------------
# Chỉ soi dòng '+' — TODO có sẵn từ trước không phải việc của ticket này.
STUBS=("${(@f)$(git diff -U0 --no-color $BASE HEAD $EXC | awk '
  /^\+\+\+ / { f = substr($0, 7); next }
  /^@@ /     { split($3, a, ","); ln = substr(a[1], 2) + 0; next }
  /^\+/      {
    s = substr($0, 2); l = tolower(s); why = ""
    if (l ~ /(todo|fixme|xxx|hack)([^a-z]|$)/)              why = "TODO/FIXME"
    else if (l ~ /not ?implemented/)                        why = "not implemented"
    else if (s ~ /\.(only|skip)\(/)                         why = ".only/.skip"
    else if (s ~ /(^|[^A-Za-z0-9_.])(xit|xdescribe|xtest|fit|fdescribe)\(/) why = "test bị tắt/chọn lọc"
    else if (s ~ /catch *(\([^)]*\))? *\{ *\}/)             why = "catch rỗng"
    if (why != "") printf "%s:%d  [%s]\n", f, ln, why
    ln++
  }')}")
STUBS=(${STUBS:#})
if (( $#STUBS )); then warn "stub" "$#STUBS dòng thêm mới có TODO/.skip/.only/catch rỗng"
else ok "stub (0)"; fi
(( $#STUBS )) && DETAIL+=("## Dấu vết stub trên dòng thêm mới" "" "${STUBS[@]/#/    }" "")

# --- 5. test: tăng, giảm, hay không đụng -----------------------------------------------------
TESTRE='(\.test\.|\.spec\.|__tests__/)'
TCH=(${(M)CHANGED:#*(.test.|.spec.|__tests__/)*})
CODE=(${CHANGED:#*(.test.|.spec.|__tests__/)*})
CODE=(${CODE:#*.md})
# Test bị xoá = D, hoặc R sang tên không còn là test (đổi đi để tắt); dời chỗ mà vẫn là test thì không.
typeset -a TDEL e
for l in "${(@f)$(git diff --name-status -M $BASE HEAD $EXC)}"; do
  e=("${(@ps:\t:)l}")
  [[ $e[2] =~ $TESTRE ]] || continue
  [[ $e[1] == D || ( $e[1] == R* && ! $e[3] =~ $TESTRE ) ]] && TDEL+=$e[2]
done
read ADD DEL <<<"$(git diff -U0 --no-color $BASE HEAD $EXC | awk '
  /^(\+\+\+|---) / { next }
  /^\+[ \t]*(it|test)(\.each[^(]*)?\(/ { a++ }
  /^-[ \t]*(it|test)(\.each[^(]*)?\(/  { d++ }
  END { print a+0, d+0 }')"
TLINE="+$ADD −$DEL test case, $#TCH file test đổi"
if (( $#CODE && ! $#TCH )); then warn "test" "đổi $#CODE file code mà không đổi file test nào"
elif (( DEL > 0 || $#TDEL )); then warn "test" "$TLINE, xoá $#TDEL file test — xem có cố ý không"
else ok "test ($TLINE)"; fi
(( $#TDEL )) && DETAIL+=("## File test bị xoá" "" "${TDEL[@]/#/    }" "")

# --- ghi ----------------------------------------------------------------------------------------
{
  print -r -- "# Inventory — $T vòng $N"
  print
  print -r -- "Máy đếm, không phán. Mỗi dòng CẦN XEM là **câu hỏi cho vai verify**, không phải kết"
  print -r -- "luận — đổi file ngoài lời khai có thể đúng (dev quên khai), cũng có thể là phình việc."
  print -r -- "Script **không chạy test**; số test ở đây là số dòng \`it(\`/\`test(\` thêm/bớt trong diff."
  print
  print -l -- '```' "${SUM[@]}" '```' ''
  print -l -- "${DETAIL[@]}"
} > $OUT

print -l -- "${SUM[@]}"
print -r -- "→ $OUT"
exit $flag
