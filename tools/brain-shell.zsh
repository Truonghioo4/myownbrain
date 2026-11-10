# brain-shell.zsh — mở phiên Claude/Codex GỐC Ở BRAIN, repo đang đứng thêm vào bằng --add-dir.
# Thay cho cài brain toàn cục (~/.claude/skills/brain, ~/.claude/rules, ~/.agents/skills, hook trong
# ~/.codex): dòng duy nhất ngoài brain là `source <brain>/tools/brain-shell.zsh` trong ~/.zshrc.
#
#   cb [đối số claude…]   phiên Claude: CLAUDE.md, .claude/, plugin brain (--plugin-dir), memory
#   cx [đối số codex…]    phiên Codex:  AGENTS.md, .agents/skills, .codex/ của brain
#
# Thư mục đang đứng (repo đích) đi qua biến BRAIN_TARGET cho hook: hướng dẫn và rule `paths:` của repo
# đích không tự nạp khi gốc phiên là brain (đo 2026-11-10, tickets/MyOwnBrain/BRAIN-ONLY/plan.md).
# Đứng trong brain thì không thêm gì. `claude`/`codex` trơn không đụng tới brain.
#
# "$@" của cb đứng TRƯỚC --add-dir: cờ đó nhận nhiều giá trị, đối số đứng sau nó bị coi là thư mục
# (đo được: prompt bị nuốt, claude -p báo thiếu input). Codex thì cờ toàn cục phải đứng trước lệnh con.
# BRAIN_SHELL_DRY=1: in lệnh sẽ chạy, mỗi đối số một dòng — tools/brain-shell.test.sh dùng.

export BRAIN_ROOT=${${(%):-%x}:A:h:h}

_brain_launch() {  # tên-công-cụ · đối số… — dựng env + lệnh rồi chạy (hoặc in khi DRY)
  local tool=$1; shift
  # Repo đích = gốc git của thư mục đang đứng (không phải repo git thì chính thư mục đó): gọi từ
  # booking/packages/functions thì phiên vẫn được đụng cả repo — package khác, docs/plans, package.json.
  local here=${PWD:A} envs=() cmd=() top
  top=$(git -C $here rev-parse --show-toplevel 2>/dev/null) && [[ -n $top ]] && here=${top:A}
  local outside=1
  [[ $here == $BRAIN_ROOT || $here == $BRAIN_ROOT/* ]] && outside=0
  (( outside )) && envs+=("BRAIN_TARGET=$here")

  if [[ $tool == claude ]]; then
    (( outside )) && envs+=(CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1)
    cmd=(claude "$@" --plugin-dir $BRAIN_ROOT)
    (( outside )) && cmd+=(--add-dir $here)
  else
    cmd=(codex -C $BRAIN_ROOT)
    (( outside )) && cmd+=(--add-dir $here)
    cmd+=("$@")
  fi

  if [[ ${BRAIN_SHELL_DRY:-} == 1 ]]; then
    print -rl -- "cd $BRAIN_ROOT" $envs $cmd
    return 0
  fi
  ( cd $BRAIN_ROOT && env $envs $cmd )
}

cb() { _brain_launch claude "$@" }
cx() { _brain_launch codex "$@" }
