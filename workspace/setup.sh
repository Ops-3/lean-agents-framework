#!/bin/bash
# setup.sh — idempotent. Links clc/klc into ~/.local/bin, installs the CDP skill
# for Claude Code and kilo, then runs doctor.   ./setup.sh [doctor]
set -e
here="$(cd "$(dirname "$0")" && pwd)"; root="$(dirname "$here")"
port="${CDP_PORT:-9222}"
doctor() {
  for c in node tmux claude kilo; do command -v $c >/dev/null && echo "ok   $c" || echo "miss $c"; done
  node -e 'process.exit(typeof WebSocket=="function"?0:1)' && echo "ok   node has WebSocket" || echo "miss node >= 22"
  node "$root/skills/browser-cdp/cdp.mjs" tabs >/dev/null 2>&1 && echo "ok   browser reachable" \
    || echo "miss browser not reachable  (see README.md)"
}
if [ "$1" != doctor ]; then
  mkdir -p ~/.local/bin
  for n in clc klc; do ln -sf "$here/$n.sh" ~/.local/bin/$n.sh; done
  for d in ~/.claude/skills ~/.config/kilo/skills; do mkdir -p "$d"; for s in "$root"/skills/*/; do ln -sfn "${s%/}" "$d/$(basename "$s")"; done; done
  echo "installed: clc.sh klc.sh (~/.local/bin) + skills: $(ls "$root/skills" | tr '\n' ' ')"
fi
doctor
