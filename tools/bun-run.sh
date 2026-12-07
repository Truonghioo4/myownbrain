#!/bin/sh
# Resolve `bun` without hardcoding a user path, then run the given script.
# Works on macOS, Linux, and Windows (Git Bash / WSL).
#
# Usage: sh tools/bun-run.sh <script.ts> [args...]
#
# Hooks run in a non-interactive shell that does not source ~/.zshrc or
# ~/.bashrc, so `bun` is often absent from PATH even when it is installed.
# We look in PATH first, then in the standard install locations.
#
# If bun is not found we exit 0 (allow) instead of failing: a missing runtime
# must never block the user's session.

BUN=$(command -v bun 2>/dev/null)

if [ -z "$BUN" ]; then
  for candidate in \
    "$HOME/.bun/bin/bun" \
    "$HOME/.bun/bin/bun.exe" \
    "$USERPROFILE/.bun/bin/bun.exe" \
    /opt/homebrew/bin/bun \
    /usr/local/bin/bun \
    /usr/bin/bun
  do
    if [ -x "$candidate" ]; then
      BUN="$candidate"
      break
    fi
  done
fi

[ -z "$BUN" ] && exit 0

exec "$BUN" "$@"
