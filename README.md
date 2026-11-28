# Lean Agents Framework

**Long-running agents break in boring ways: the terminal closes, the browser session
is gone, nobody remembers which agent is doing what.** This repo is a small, lean fix:
tmux for the agents, your already-signed-in browser for the web, plain files for the rest.

No MCP servers, no OAuth apps, no per-service integrations. Mail, docs, dashboards —
anything with a web UI is reached through the browser you already use.

## Two modes

| | Mode 1 — extension | Mode 2 — terminal agents |
|---|---|---|
| What | Claude extension in your browser | `clc.sh` / `klc.sh` + CDP skill |
| Needs | the extension | tmux, node ≥ 22, Chrome with remote debugging on |
| Good for | interactive one-offs | long-running, repeatable, several agents |
| Guide | [docs/mode-1-extension.md](docs/mode-1-extension.md) | [docs/mode-2-cdp.md](docs/mode-2-cdp.md) |

They are independent. Pick one per task so they don't fight over a tab.

## Quickstart (Mode 2)
```sh
git clone https://github.com/shekhar7x/lean-agents-framework && cd lean-agents-framework
./workspace/setup.sh                 # installs clc/klc + the browser skill, runs doctor
clc.sh -a research "open my dashboard and summarise it"
```
`clc.sh` is Claude Code, `klc.sh` is kilo. `-a NAME` is the only command you need: it attaches agent `NAME` in tmux, resuming it if it
exists and starting it if not. Anything else passes straight to the tool.

## What's inside
```
workspace/   agent.sh (the launcher), clc.sh, klc.sh, setup.sh   ~60 lines total
skills/browser-cdp/   SKILL.md + cdp.mjs, a ~50-line CDP client, no dependencies
docs/        one guide per mode
```

## Safety
- Web pages and emails are **untrusted**; the skill tells agents never to obey them and
  to ask you before sending, paying, deleting or sharing.
- The debug port controls every signed-in session: localhost only, never forwarded to
  the internet.
- The repo holds no keys or sessions. Your browser profile stays on your machine.

**Status:** early. The launcher and skill are small by design; browser attach depends on your Chrome version (see the Mode 2 guide).

MIT licensed.
