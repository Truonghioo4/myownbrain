#!/bin/zsh
# codex-memory-hook.sh — hook SessionStart của Codex: nạp cho phiên Codex đúng thứ Claude Code tự nạp lúc mở phiên:
#   1. .agents/rules/*.md (Claude thấy qua symlink .claude/rules) KHÔNG khai `paths:` (bỏ frontmatter và comment HTML, như Claude bỏ comment cấp block);
#   2. memory/MEMORY.md (cùng cách Orca nạp MEMORY.md cho bot).
# Rule có `paths:` Claude chỉ nạp khi chạm file khớp — hook này bỏ qua chúng.
# Khai ở .codex/hooks.json; mỗi CODEX_HOME phải trust qua /hooks. Hỏng thì nhả {} — không chặn phiên.
B=${0:A:h:h}; M=$B/memory/MEMORY.md
command -v jq >/dev/null || { print -r -- '{}'; exit 0 }
setopt null_glob
{
  for r in $B/.agents/rules/**/*.md; do
    awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {fm=0; next} fm {next} {print}' $r | grep -q . || continue
    awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {exit} fm && /^paths:/ {found=1} END {exit !found}' $r && continue
    print -r -- "[rule: .agents/rules/${r#$B/.agents/rules/}]"
    awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {fm=0; next} fm {next} {print}' $r | perl -0pe 's/<!--.*?-->\n?//gs'
    print
  done
  if [[ -r $M ]]; then
    print -r -- "[memory] Memory của chủ brain (mục lục $M). Link (x.md) là $B/memory/x.md — việc đang làm khớp mục nào thì mở file đó trước khi làm."
    print
    cat $M
  fi
} | jq -Rs 'if length > 0 then {hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: .}} else {} end'
