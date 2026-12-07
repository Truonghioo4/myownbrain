#!/bin/zsh
# memory-format.sh — soát KHUÔN của file tri thức. CHỈ ĐỌC, không sửa file nào.
# Dùng: zsh tools/memory-format.sh [gốc-repo] [file...]
#   không cho file nào → soát toàn bộ memory/
#   có cho file        → chỉ soát đúng những file đó (dùng cho hook và cho skill)
#
# Hai hạng, cố ý khác nhau:
#   LỖI — máy quyết được, đổi exit code thành 1.
#   xem — máy KHÔNG quyết được, chỉ in ra. Luật cấm path tuyệt đối có ba loại
#         (con trỏ phải sửa · lệnh trích nguyên văn phải giữ · văn nói về path phải giữ);
#         máy không phân biệt nổi nên chặn cứng ở đây sẽ chặn oan đúng loại nên giữ.
emulate -L zsh
setopt null_glob

R=${0:A:h:h}  # tools/ → repo root (moved from brain-doctor/scripts 07/12/2026)
if [[ -n $1 && -d $1 ]]; then R=$1; shift; fi
files=("$@")

bad=0
err() { print -r -- "LỖI ${1}: ${2}"; bad=1 }
adv() { print -r -- "xem ${1}: ${2}" }

fm()   { awk '/^---$/{n++; next} n==1{print} n==2{exit}' "$1" }
body() { awk '/^---$/{n++; next} n>=2{print}' "$1" }
val()  { print -r -- "$1" | awk -F': *' -v k="$2" '$0 ~ "^ *" k ":" {print $2; exit}' | tr -d '"'\''  ' }

check_memory() {
  local f=$1 t=${f:t} F k miss ty nm M n
  F=$(fm "$f")

  miss=()
  for k in name description metadata; do
    print -r -- "$F" | grep -qE "^${k}:" || miss+=$k
  done
  if (( $#miss )); then err $t "thiếu trường frontmatter: ${(j:, :)miss}"; fi

  ty=$(val "$F" type)
  case $ty in
    user|feedback|project|reference) ;;
    '') err $t "thiếu metadata.type" ;;
    *)  err $t "metadata.type '$ty' không thuộc bốn loại user/feedback/project/reference" ;;
  esac

  nm=$(val "$F" name)
  if [[ -n $nm && $nm != ${t%.md} ]]; then
    err $t "name '$nm' không khớp tên file"
  fi

  M=$R/memory/MEMORY.md; n=0
  [[ -f $M ]] && n=$(grep -cF "](${t})" "$M")
  if (( n != 1 )); then
    err $t "MEMORY.md có $n dòng con trỏ '](${t})', phải đúng 1"
  fi
}

scan_paths() {
  local f=$1 t=${f:t} lines
  lines=$(grep -nE '(/Users|/home)/|\.superpowers|(^|[^A-Za-z0-9_.])~/' "$f" 2>/dev/null \
          | cut -d: -f1 | paste -sd, -)
  if [[ -n $lines ]]; then
    adv $t "path tuyệt đối ở dòng $lines — tự phân loại: con trỏ thì sửa, lệnh/output trích nguyên văn thì giữ"
  fi
}

if (( ${#files} == 0 )); then
  files=($R/memory/*.md)
fi

nl=0; nm=0
for f in $files; do
  if [[ ! -f $f ]]; then err ${f:t} "không tồn tại"; continue; fi
  case ${f:A} in
    */memory/MEMORY.md)       ;;
    */memory/*.md)            check_memory "$f"; scan_paths "$f"; nm=$((nm+1)) ;;
  esac
done

if (( bad == 0 )); then print -r -- "ok khuôn ($nm memory)"; fi
exit $bad
