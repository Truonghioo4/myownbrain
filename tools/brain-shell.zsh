# brain-shell.zsh — mở phiên Claude/Codex GỐC Ở BRAIN, repo đang đứng thêm vào bằng --add-dir.
# Thay cho cài brain toàn cục (~/.claude/skills/brain, ~/.claude/rules, ~/.agents/skills, hook trong
# ~/.codex): dòng duy nhất ngoài brain là `source <brain>/tools/brain-shell.zsh` trong ~/.zshrc.
#
#   claude-brain [đối số claude…]   phiên Claude: CLAUDE.md, .claude/ (skill, vai, hook, rule, memory)
#   codex-brain [đối số codex…]    phiên Codex:  AGENTS.md, .agents/skills, .codex/ của brain
#
# Thư mục đang đứng (repo đích) đi qua biến BRAIN_TARGET cho hook: hướng dẫn và rule `paths:` của repo
# đích không tự nạp khi gốc phiên là brain (đo 2026-11-10, tickets/MyOwnBrain/BRAIN-ONLY/plan.md).
# Đứng trong brain thì không thêm gì. `claude`/`codex` trơn không đụng tới brain.
#
# "$@" của claude-brain đứng TRƯỚC --add-dir: cờ đó nhận nhiều giá trị, đối số đứng sau nó bị coi là thư mục
# (đo được: prompt bị nuốt, claude -p báo thiếu input). Codex thì cờ toàn cục phải đứng trước lệnh con.
# BRAIN_SHELL_DRY=1: in lệnh sẽ chạy, mỗi đối số một dòng — tools/brain-shell.test.sh dùng.

export BRAIN_ROOT=${${(%):-%x}:A:h:h}

# Phiên gốc ở brain KHÔNG nạp cấu hình cấp dự án của repo đích — cả hai nền chỉ đọc settings, hook,
# MCP, agent của GỐC phiên. Repo có guard riêng (vd subscriptions: guard-git, guard-dangerous-bash) mất
# guard trong phiên claude-brain/codex-brain; ngược lại luật của brain áp lên việc ở repo đích. Chủ brain chốt 2026-11-10:
# không nạp chéo, chỉ cảnh báo ra stderr để biết mà mở `claude`/`codex` trơn khi cần (review #3).
_brain_target_warn() {  # tên-công-cụ · repo đích
  # File này được source vào shell tương tác của chủ brain, nơi bật nobareglobqual (đo 2026-11-10):
  # đặt lại option zsh mặc định, chỉ trong hàm.
  emulate -L zsh
  local tool=$1 t=$2 found=() mcp g
  if [[ $tool == claude ]]; then
    for f in .claude/settings.json .claude/settings.local.json; do
      [[ -f $t/$f ]] || continue
      if command -v jq >/dev/null 2>&1 && jq -e '(.hooks // {}) | length > 0' $t/$f >/dev/null 2>&1; then
        found+=("$f (có hooks)")
      else
        found+=("$f")
      fi
    done
    if [[ -f $t/.mcp.json ]]; then
      mcp=$(jq -r '(.mcpServers // {}) | keys | join(", ")' $t/.mcp.json 2>/dev/null)
      found+=(".mcp.json${mcp:+ ($mcp)}")
    fi
    # Glob phải nằm trong phép gán mảng — trong [[ ]] zsh không mở rộng glob, điều kiện luôn đúng.
    for d in .claude/agents .claude/commands .claude/skills; do g=($t/$d/*(N[1])); (( $#g )) && found+=("$d/"); done
  else
    for f in .codex/hooks.json .codex/config.toml; do [[ -f $t/$f ]] && found+=("$f"); done
    g=($t/.agents/skills/*(N[1])); (( $#g )) && found+=(".agents/skills/")
  fi
  (( $#found )) || return 0
  print -u2 -r -- "brain: phiên gốc ở brain KHÔNG nạp cấu hình riêng của ${t:t}: ${(j:; :)found}."
  print -u2 -r -- "       Việc cần chúng (guard, MCP, agent của repo) thì mở \`$tool\` trơn trong repo đó."
}

_brain_launch() {  # tên-công-cụ · đối số… — dựng env + lệnh rồi chạy (hoặc in khi DRY)
  emulate -L zsh   # như _brain_target_warn: không thừa hưởng option của shell tương tác
  local tool=$1; shift
  # Repo đích = gốc git của thư mục đang đứng (không phải repo git thì chính thư mục đó): gọi từ
  # booking/packages/functions thì phiên vẫn được đụng cả repo — package khác, docs/plans, package.json.
  local here=${PWD:A} envs=() cmd=() top
  top=$(git -C $here rev-parse --show-toplevel 2>/dev/null) && [[ -n $top ]] && here=${top:A}
  local outside=1
  [[ $here == $BRAIN_ROOT || $here == $BRAIN_ROOT/* ]] && outside=0
  (( outside )) && envs+=("BRAIN_TARGET=$here")
  (( outside )) && _brain_target_warn $tool $here

  if [[ $tool == claude ]]; then
    (( outside )) && envs+=(CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1)
    cmd=(claude "$@")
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

claude-brain() { _brain_launch claude "$@" }
codex-brain() { _brain_launch codex "$@" }
