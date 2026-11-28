#!/bin/bash
# agent.sh <claude|kilo> <command>   (used through clc.sh / klc.sh)
#   -a NAME [PROMPT]   attach agent NAME in tmux; resume it, or start it if new
#   ls                 list running agents
#   say NAME TEXT|FILE tell an agent something (a file path sends "read this file")
#   peek NAME          show the agent's last screen
#   stop NAME          stop an agent
#   anything else      passed straight to the tool
set -e
tool="$1"; shift
case "$tool" in
  claude) cmd() { printf 'claude -r %q || claude --name %q %q' "$1" "$1" "$2"; } ;;
  kilo)   cmd() { echo "kilo -c || kilo"; } ;;
  *) echo "usage: agent.sh <claude|kilo> ..." >&2; exit 2 ;;
esac
command -v tmux >/dev/null || { echo "tmux not installed" >&2; exit 1; }
case "$1" in
  -a) command -v "$tool" >/dev/null || { echo "$tool not installed" >&2; exit 1; }
      tmux has-session -t "$2" 2>/dev/null || tmux new-session -d -s "$2" -c "$PWD" "$(cmd "$2" "$3")"
      [ -n "$TMUX" ] && tmux switch-client -t "$2" || tmux attach -t "$2" || true ;;
  ls)   tmux ls 2>/dev/null || echo "no agents running" ;;
  say)  n="$2"; shift 2; t="$*"; [ -f "$t" ] && t="Read $(cd "$(dirname "$t")" && pwd)/$(basename "$t") and do it."
        tmux send-keys -t "$n" -l "$t"; tmux send-keys -t "$n" Enter ;;
  peek) tmux capture-pane -p -t "$2" | grep -v '^$' | tail -25 ;;
  stop) tmux kill-session -t "$2" ;;
  *)    exec "$tool" "$@" ;;
esac
