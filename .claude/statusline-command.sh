#!/bin/bash

input=$(cat)

dir=$(basename "$(echo "$input" | jq -r '.workspace.current_dir')")
model=$(echo "$input" | jq -r '.model.display_name' | sed -E 's/ *\([^)]*\)$//')
effort=$(echo "$input" | jq -r '.effort.level // empty')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
used_tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')

branch=$(git --no-optional-locks branch --show-current 2>/dev/null)

# Format a token count as e.g. 64.2k or 1.5M
format_tokens() {
  local n="$1"
  if [ "$n" -ge 1000000 ]; then
    echo "$(echo "scale=1; $n / 1000000" | bc | sed -E 's/\.0$//')M"
  elif [ "$n" -ge 1000 ]; then
    echo "$(echo "scale=1; $n / 1000" | bc | sed -E 's/\.0$//')k"
  else
    echo "$n"
  fi
}

# Show current tokens used in context (realtime)
context_label=""
if [ -n "$used_tokens" ]; then
  context_label="$(format_tokens "$used_tokens") tokens"
fi

bar=""
bar_color=""
if [ -n "$used" ]; then
  filled=$(printf '%.0f' "$(echo "$used / 10" | bc -l)")
  [ "$filled" -gt 10 ] && filled=10
  empty=$((10 - filled))

  used_int=$(printf '%.0f' "$used")
  if [ "$used_int" -lt 50 ]; then
    bar_color="\033[38;5;114m"
  elif [ "$used_int" -lt 80 ]; then
    bar_color="\033[38;5;221m"
  else
    bar_color="\033[38;5;203m"
  fi

  bar="["
  for i in $(seq 1 "$filled"); do bar="${bar}#"; done
  for i in $(seq 1 "$empty"); do bar="${bar}-"; done
  bar="${bar}] ${used_int}%"
fi

printf '\033[38;5;110m%s\033[0m' "$dir"
[ -n "$branch" ] && printf ' \033[38;5;208m(%s)\033[0m' "$branch"
printf ' \033[38;5;141m%s\033[0m' "$model"
[ -n "$effort" ] && printf '\033[38;5;141m · %s\033[0m' "$effort"
[ -n "$context_label" ] && printf ' \033[2m(%s)\033[0m' "$context_label"
[ -n "$bar" ] && printf " ${bar_color}%s\033[0m" "$bar"
printf '\n'
