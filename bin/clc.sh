#!/bin/bash
# clc.sh — Claude Code agents, kept alive in tmux.
#   clc.sh -a NAME [PROMPT]   attach agent NAME: resumes it, or starts it if new
#   clc.sh list               agents running now
#   clc.sh <anything else>    goes straight to claude
case "$1" in
  list) tmux ls 2>/dev/null || echo "no agents running" ;;
  -a)   n="$2"; p=""; [ -n "$3" ] && p=$(printf ' %q' "$3")
        tmux has-session -t "$n" 2>/dev/null ||
          tmux new-session -d -s "$n" -c "$PWD" "claude -r $(printf %q "$n") || claude --name $(printf %q "$n")$p"
        if [ -n "$TMUX" ]; then tmux switch-client -t "$n"; else tmux attach -t "$n" || true; fi ;;
  *)    exec claude "$@" ;;
esac
