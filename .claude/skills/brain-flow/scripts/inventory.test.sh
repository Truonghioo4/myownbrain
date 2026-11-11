#!/bin/zsh
# inventory.test.sh — tự kiểm inventory.sh trên repo git giả. Không đụng repo thật.
# Chạy: zsh .claude/skills/brain-flow/scripts/inventory.test.sh
# MyOwnBrain: 07/12/2026 đổi bố cục ticket sang tickets/<app>/<slug>/ + <worktree>/.run/ (70-decisions/2026-12-07-kho-ticket-tap-trung-trong-brain.md); v2: lời khai ở .run/dev.md mục ## Round, .run/inventory.md.
#
# Có đối chứng âm (ca sạch phải exit 0, không một dòng CẦN XEM) — thiếu nó thì không phân biệt được
# "máy đếm đúng" với "máy báo CẦN XEM cho mọi thứ".
emulate -L zsh
setopt null_glob

S=${0:A:h}/inventory.sh
T=$(mktemp -d) || exit 1
trap "rm -rf $T" EXIT

pass=0; fail=0
chk() {  # tên · điều kiện đúng
  if eval "$2"; then print "  ok   $1"; (( pass++ ))
  else print "  FAIL $1"; print -r -- "$OUTP" | sed 's/^/         /'; (( fail++ )); fi
}
inv() { OUTP=$(cd $R && zsh $S "$@" 2>&1); CODE=$? }
# lời khai của dev: mục `## Round 0` trong .run/dev.md (theo phần: tham số 2 = dev-<part>)
dev() { print -rl -- "# sb-feature · dev" "" "## Round 0 · commit abc1234 · 07/12 10:00" "" "$1" > $RN/${2:-dev}.md }

mkrepo() {
  R=$T/$1; mkdir -p $R && cd $R
  git init -q -b master . && git config user.email t@t && git config user.name t
  A=$T/tickets-$1/sb-feature; RN=$R/.run; mkdir -p src docs/plans $A $RN
  print "TK-1\n$A" > docs/plans/.flow-active
  print 'export const a = 1' > src/a.js
  print 'it("a", () => {})' > src/a.test.js
  git add src && git commit -qm base
  git checkout -qb feat/TK-1
}

print "A. đối chứng âm — ca sạch"
mkrepo clean
print 'export const a = 2' > src/a.js
print 'it("a", () => {})\nit("a2", () => {})' > src/a.test.js
git add src && git commit -qm work
dev 'Đổi: src/a.js:1, src/a.test.js:2'
inv TK-1 1
chk "exit 0"                       '(( CODE == 0 ))'
chk "không dòng CẦN XEM nào"        '[[ $OUTP != *"CẦN XEM"* ]]'
chk "đếm +1 test case"              '[[ $OUTP == *"+1 −0 test case"* ]]'
chk "ghi .run/inventory.md"         '[[ -f $RN/inventory.md ]]'
chk ".run không tính là bẩn"        '[[ $OUTP != *"CẦN XEM chưa commit"* ]]'
chk "docs/plans không tính là bẩn"  '[[ $OUTP == *"ok chưa commit (0)"* ]]'

# Phiên `claude-brain` gốc ở brain: cwd là brain, repo đích đi qua BRAIN_TARGET (BRAIN-ONLY Task 6).
CLEAN=$R; BR=${S:h:h:h:h:h}
OUTP=$(cd $BR && BRAIN_TARGET=$CLEAN zsh $S TK-1 1 2>&1); CODE=$?
chk "cwd brain + BRAIN_TARGET → chạy trên repo đích" '(( CODE == 0 )) && [[ $OUTP == *"+1 −0 test case"* ]]'
OUTP=$(cd $T && BRAIN_TARGET=$CLEAN zsh $S TK-1 1 2>&1); CODE=$?
chk "cwd ngoài git + BRAIN_TARGET → repo đích"   '(( CODE == 0 ))'
mkdir -p $T/khac && git -C $T/khac init -q
OUTP=$(cd $T/khac && BRAIN_TARGET=$CLEAN zsh $S TK-1 1 2>&1); CODE=$?
chk "cwd là repo khác brain → cwd thắng BRAIN_TARGET" '(( CODE == 2 )) && [[ $OUTP == *"$T/khac"* ]]'
cd $CLEAN

print "B. mỗi loại lệch bị bắt"
mkrepo dirty
print 'export const a = 2 // TODO sửa sau' > src/a.js
print 'export const b = 1' > src/b.js
print 'try { x() } catch (e) {}' >> src/b.js
git add src && git commit -qm work
dev 'Đổi: src/a.js'
print 'rác' > src/c.js
inv TK-1 1
chk "exit 1"                        '(( CODE == 1 ))'
chk "bắt file chưa commit"          '[[ $OUTP == *"CẦN XEM chưa commit → 1 file"* ]]'
chk "bắt file không khai"           '[[ $OUTP == *"CẦN XEM lời khai → 1/2"* ]]'
chk "bắt TODO + catch rỗng"         '[[ $OUTP == *"CẦN XEM stub → 2 dòng"* ]]'
chk "path:line đúng của catch"      'grep -q "src/b.js:2  \[catch rỗng\]" $RN/inventory.md'
chk "đổi code không đổi test"       '[[ $OUTP == *"CẦN XEM test → đổi 2 file code"* ]]'

print "A2. báo cáo dev theo phần (dev-<part>.md) vẫn được đối chiếu"
mkrepo part
print 'export const a = 2' > src/a.js
print 'it("a", () => {})\nit("a2", () => {})' > src/a.test.js
git add src && git commit -qm work
dev 'Đổi: src/a.js:1, src/a.test.js:2' dev-home-checklist
inv TK-1 1
chk "theo phần: exit 0, lời khai ok" '(( CODE == 0 )) && [[ $OUTP == *"ok lời khai"* ]]'

print "A3. chỉ mục ## Round là lời khai; mục Round cũ vẫn tính"
mkrepo sect
print 'export const a = 2' > src/a.js
print 'it("a", () => {})\nit("a2", () => {})' > src/a.test.js
git add src && git commit -qm work
print -rl -- "# sb-feature · dev" "" "## Tasks" "" "### 01 · Scope: src/a.js" "" "## Round 0 · commit abc1234 · 07/12 10:00" "" "Đổi: src/a.test.js" > $RN/dev.md
inv TK-1 1
chk "file chỉ nhắc ở ## Tasks → không tính là khai" '[[ $OUTP == *"CẦN XEM lời khai → 1/2"* ]]'
print -rl -- "# sb-feature · dev" "" "## Round 1 · commit def5678 · 07/12 11:00" "" "Đổi: src/a.test.js" "" "## Round 0 · commit abc1234 · 07/12 10:00" "" "Đổi: src/a.js" > $RN/dev.md
inv TK-1 2
chk "mục Round cũ vẫn là lời khai"   '(( CODE == 0 )) && [[ $OUTP == *"ok lời khai"* ]]'
chk "inventory.md ghi đè, mang vòng 2" 'grep -q "vòng 2" $RN/inventory.md && [[ -z $(print $RN/inventory-*(N)) ]]'

print "C. test bị xoá / bị tắt"
mkrepo tests
print 'it.skip("a", () => {})' > src/a.test.js
git add src && git commit -qm work
dev 'src/a.test.js'
inv TK-1 2
chk "bắt .skip"                     '[[ $OUTP == *"CẦN XEM stub → 1 dòng"* ]]'
chk "vòng 2 ghi đè inventory.md"    'grep -q "vòng 2" $RN/inventory.md'
git rm -q src/a.test.js && git commit -qm drop
inv TK-1 2
chk "bắt file test bị xoá"          '[[ $OUTP == *"xoá 1 file test"* ]]'

print "D. không đếm được thì exit 2, không bao giờ 0"
mkrepo nodev
inv TK-1 1
chk "0 commit → CẦN XEM"            '[[ $OUTP == *"CẦN XEM commit → 0 commit"* ]]'
chk "thiếu .run/dev → CẦN XEM"      '[[ $OUTP == *"CẦN XEM lời khai → không có .run/dev"* ]]'
inv TK-404 1
chk "ticket không có thư mục → 2"   '(( CODE == 2 ))'
print "TK-1" > $R/docs/plans/.flow-active
inv TK-1 1
chk "marker thiếu dòng 2 → 2"       '(( CODE == 2 ))'
rm $R/docs/plans/.flow-active
inv TK-1 1
chk "không có marker → 2"           '(( CODE == 2 ))'
inv TK-1
chk "thiếu số vòng → 2"             '(( CODE == 2 ))'
inv TK-1 1 --base khong-ton-tai
chk "base không tồn tại → 2"        '(( CODE == 2 ))'
OUTP=$(cd $T && zsh $S TK-1 1 2>&1); CODE=$?
chk "ngoài repo git → 2"            '(( CODE == 2 ))'

print "E. test bị đổi tên (AC7 của PRECOMMIT-RENAME) — đổi đi là xoá, dời chỗ vẫn là test thì không"
mkrepo ren
git mv src/a.test.js src/a.disabled.js; print 'it("c", () => {})' > src/c.test.js
git add src && git commit -qm work
dev 'Đổi: src/a.disabled.js, src/c.test.js'
NS=$(git diff --name-status -M master HEAD); E42=$'R100\tsrc/a.test.js\tsrc/a.disabled.js'
chk "TC-42 tiền đề: R100 a.test.js → a.disabled.js" '[[ $NS == *$E42* ]]'
inv TK-1 1
chk "TC-42 exit 1"                                   '(( CODE == 1 ))'
chk "TC-42 đúng 1 dòng CẦN XEM, là test … xoá 1 file test" \
    '(( $(print -r -- "$OUTP" | grep -c "^CẦN XEM") == 1 )) && [[ $OUTP == *"CẦN XEM test → "*"xoá 1 file test"* ]]'
chk "TC-42 inventory.md liệt kê src/a.test.js"      'grep -qx "    src/a.test.js" $RN/inventory.md'
mkrepo ren-rm
git rm -q src/a.test.js; print 'it("c", () => {})' > src/c.test.js
git add src && git commit -qm work
dev 'Đổi: src/a.test.js, src/c.test.js'
inv TK-1 1
chk "TC-43 git rm (đối chứng V2): exit 1, xoá 1 file test" '(( CODE == 1 )) && [[ $OUTP == *"xoá 1 file test"* ]]'
mkrepo ren-code
git mv src/a.js src/b.js; print 'it("a", () => {})\nit("a2", () => {})' > src/a.test.js
git add src && git commit -qm work
dev 'Đổi: src/b.js, src/a.test.js'
inv TK-1 1
chk "TC-44 đổi tên file code: exit 0, không CẦN XEM" '(( CODE == 0 )) && [[ $OUTP != *"CẦN XEM"* ]]'
mkrepo ren-move
mkdir -p src/__tests__ && git mv src/a.test.js src/__tests__/a.test.js && git commit -qm work
dev 'Đổi: src/__tests__/a.test.js'
inv TK-1 1
chk "TC-45 test dời vào __tests__/: exit 0, ok test" '(( CODE == 0 )) && [[ $OUTP == *"ok test ("* && $OUTP != *"CẦN XEM"* ]]'
mkrepo ren-spec
git checkout -q master && print 'it("s", () => {})' > src/a.spec.js && git add src && git commit -qm spec
git checkout -qB feat/TK-1
mkdir -p src/__tests__ && git mv src/a.spec.js src/__tests__/a.spec.js && git commit -qm work
dev 'Đổi: src/__tests__/a.spec.js'
inv TK-1 1
chk "TC-45 spec dời vào __tests__/: exit 0, ok test" '(( CODE == 0 )) && [[ $OUTP == *"ok test ("* && $OUTP != *"CẦN XEM"* ]]'

print "\n$pass ok, $fail FAIL"
(( fail == 0 ))
