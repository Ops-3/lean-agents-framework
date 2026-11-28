#!/bin/bash
# agent.sh <claude|kilo> [-a NAME | -n NAME [PROMPT] | ARGS...]
#   -a NAME   attach tmux session NAME, creating it (resuming the agent) if missing
#   -n NAME   start a fresh agent in a new tmux session NAME
#   ARGS      passed straight to the tool
# Agents live in tmux so they survive terminals closing; talk to one with:
#   tmux send-keys -t NAME -l "message"; tmux send-keys -t NAME Enter
set -e
tool="$1"; shift
case "$tool" in
  claude) fresh() { printf 'claude --name %q %q' "$1" "$2"; }; resume() { echo "claude -r '$1' || claude --name '$1'"; } ;;
  kilo)   fresh() { echo "kilo"; };                             resume() { echo "kilo -c || kilo"; } ;;
  *) echo "usage: agent.sh <claude|kilo> ..." >&2; exit 2 ;;
esac
command -v "$tool" >/dev/null || { echo "$tool not installed" >&2; exit 1; }
command -v tmux >/dev/null || { echo "tmux not installed" >&2; exit 1; }
start() { # NAME CMD
  tmux has-session -t "$1" 2>/dev/null || tmux new-session -d -s "$1" -c "$PWD" "$2"
  [ -n "$TMUX" ] && tmux switch-client -t "$1" || tmux attach -t "$1" || true
}
case "$1" in
  -a) start "$2" "$(resume "$2")" ;;
  -n) start "$2" "$(fresh "$2" "$3")" ;;
  *)  exec "$tool" "$@" ;;
esac
