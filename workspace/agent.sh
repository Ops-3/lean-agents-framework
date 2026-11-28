#!/bin/bash
# agent.sh <claude|kilo> [-a NAME [PROMPT] | ARGS...]
#   -a NAME   the one command: attach agent NAME in tmux, resuming it if it exists,
#             starting it (with PROMPT) if it doesn't
#   ARGS      passed straight to the tool
# Talk to a running agent: tmux send-keys -t NAME -l "message"; tmux send-keys -t NAME Enter
set -e
tool="$1"; shift
case "$tool" in
  claude) cmd() { printf 'claude -r %q || claude --name %q %q' "$1" "$1" "$2"; } ;;
  kilo)   cmd() { echo "kilo -c || kilo"; } ;;
  *) echo "usage: agent.sh <claude|kilo> ..." >&2; exit 2 ;;
esac
command -v "$tool" >/dev/null || { echo "$tool not installed" >&2; exit 1; }
command -v tmux >/dev/null || { echo "tmux not installed" >&2; exit 1; }
if [ "$1" = -a ]; then
  tmux has-session -t "$2" 2>/dev/null || tmux new-session -d -s "$2" -c "$PWD" "$(cmd "$2" "$3")"
  [ -n "$TMUX" ] && tmux switch-client -t "$2" || tmux attach -t "$2" || true
else
  exec "$tool" "$@"
fi
