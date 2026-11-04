#!/bin/sh
# run-audit.sh — launchd wrapper invokes Claude Code headless with /audit-sessions.
# Bun + launchd needs ulimit bump (FD limit) per the owner's feedback memory.

set -e
ulimit -n 65536

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
cd "$HOME/Workspaces/MyOwnBrain"
# Tiến trình nền: tắt hook brain (BRAIN_HOOKS_OFF) để không ghi telemetry của phiên tự động.
export BRAIN_HOOKS_OFF=1

LOG_DIR="$HOME/.claude/logs/audit-sessions"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/$(date +%Y-%m-%d).log"

{
  echo "=== audit-sessions started $(date -Iseconds) ==="
  /opt/homebrew/bin/claude -p "/audit-sessions" 2>&1
  echo "=== audit-sessions finished $(date -Iseconds) ==="
} >> "$LOG_FILE" 2>&1
