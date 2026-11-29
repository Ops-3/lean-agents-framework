#!/bin/bash
# klc.sh — kilo agents, kept alive in tmux.
#   klc.sh -a NAME   attach agent NAME: attaches if it is running, starts kilo in this folder if new
#   klc.sh list      agents running now
#   klc.sh <anything else>   goes straight to kilo
case "$1" in
  list) tmux ls 2>/dev/null || echo "no agents running" ;;
  -a)   n="$2"
        tmux has-session -t "$n" 2>/dev/null || tmux new-session -d -s "$n" -c "$PWD" "kilo"
        if [ -n "$TMUX" ]; then tmux switch-client -t "$n"; else tmux attach -t "$n" || true; fi ;;
  *)    exec kilo "$@" ;;
esac
