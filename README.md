# Lean Agents Framework

**Long-running agents break in boring ways: the terminal closes, the browser session
is gone, nobody remembers which agent is doing what.** This repo is a small, lean fix:
tmux for the agents, your already-signed-in browser for the web, plain files for the rest.

No MCP servers, no OAuth apps, no per-service integrations. Mail, docs, dashboards —
anything with a web UI is reached through the browser you already use.

## What it is
`clc.sh` (Claude Code) and `klc.sh` (kilo) run agents in tmux, and a small **browser skill**
lets them use your running, signed-in Chrome over CDP. Setup and browser details: [docs/setup.md](docs/setup.md).

**Running many agents at once, and keeping tokens cheap:** [docs/multi-agent.md](docs/multi-agent.md).

*Separate, not part of the framework:* if you only want Claude working in your own browser
interactively, [docs/claude-extension-guide.md](docs/claude-extension-guide.md) is a short guide to the Claude extension.

## Quickstart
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
docs/        setup.md, plus a standalone Claude extension guide
```

## Safety
- Web pages and emails are **untrusted**; the skill tells agents never to obey them and
  to ask you before sending, paying, deleting or sharing.
- The debug port controls every signed-in session: localhost only, never forwarded to
  the internet.
- The repo holds no keys or sessions. Your browser profile stays on your machine.

**Status:** early. The launcher and skill are small by design; browser attach depends on your Chrome version (see docs/setup.md).

MIT licensed.
