# Lean Agents Framework (`laf`)

Coding agents that stay alive in tmux, reopen from anywhere, and come back in the right folder.
A plain word is an agent name. Everything else is a flag.

```sh
laf research                          # start an agent called "research", or reattach to it
laf rs1 -d -p "summarise my tabs"     # start in the background with a first task
laf                                   # list agents: name, engine, running/stopped, folder, task
```

## Install

You need `tmux`, bash and [Claude Code](https://claude.com/claude-code).

```sh
curl -fsSL https://raw.githubusercontent.com/shekhar7x/lean-agents-framework/main/bin/setup.sh | bash
```

It is safe to run again. Running it again, or `laf --update`, downloads the latest version, reinstalls it and keeps
your config and agent list. Prefer to read it first? `git clone https://github.com/shekhar7x/lean-agents-framework`,
then `bin/setup.sh` does the same.

This puts `laf`, `lafc` and `lafk` in `~/.local/bin` (make sure that folder is on your PATH), adds a Claude skill so
your agents know how to use `laf`, and creates a starter config at `~/.config/laf/config`.

For browser use, install the Claude extension in each Chrome profile you want agents to control.

## How it works

- **tmux** keeps each agent running under its name. Close the terminal, come back later, run the same line.
- **A small list** (`~/.local/state/laf/agents.tsv`: name, engine, folder, created, started, task) remembers every agent.
  If one has stopped (reboot, crash), `laf NAME` restarts it **in its original folder**, from any directory. Claude
  resumes the conversation by name.
- **Claude starts with the Chrome extension and Remote Control on**, so it can use your signed-in browser and you can
  follow it from claude.ai/code or your phone. If your plan doesn't include Remote Control, put `LAF_REMOTE=0`
  in your config.
- **Claude agents run with all permissions allowed**: no approval prompts, like `--dangerously-skip-permissions`. That is
  what lets them work while you are away, and it also means they can run any command and use your signed-in browser.
  Turn it off with `LAF_SKIP_PERMS=0` in your config. Kilo has no such flag; its approvals come from kilo's own config.

## Commands

| | |
|---|---|
| `laf NAME` | start the agent, or reattach if it exists. New agents start in the current folder |
| `-d` | start in the background (no attach). Needed when starting several names or from inside another agent |
| `-p "task"`, `--prompt` | first task. Delivered when the agent starts or restarts; not sent to an agent that is already running |
| `-e claude\|kilo` | engine for a new agent (default claude) |
| `--here` | re-record the agent's folder as the current one |
| `laf rs0 rs1 rs2 -d -p "task"` | start several at once |
| `lafc`, `lafk` | same as `laf -e claude` / `laf -e kilo` |
| `laf`, `laf --list [PATTERN] [-v]`, `laf -l` | list agents: state, last activity, folder, task (`-v` adds the last output line) |
| `laf --read NAME [LINES] [PAGE]` | the last 20 lines of an agent's screen; `--read rs1 50` for 50, `--read rs1 20 2` for the 20 before those |
| `laf --stop rs0 rs1`, `laf --stop ks+ rs+` | stop agents (no confirmation); they stay in the list and `laf NAME` restarts them |
| `laf --delete NAME` or `rs+` | list what would be deleted (deletes nothing) |
| `laf --delete NAME --confirm` | stop the agent and forget it; add `--history` to also delete its conversation |
| `laf --import [PATTERN]` | list past claude/kilo sessions named like `ks1`, `ic0` that laf doesn't know yet; `--confirm` registers them, `--all` allows any name |
| `laf --update` | download the latest laf from GitHub and reinstall it (keeps your config and agent list) |
| `laf --help` | the same guide in your terminal |

A name always means the same agent, and an agent keeps its engine. To start a different one, use a different name.
Patterns work with `--list`, `--stop`, `--delete` and `--import`; starting needs an exact name. In a pattern, `+` means
any characters: `rs+` matches `rs0`, `rs10`. Use `+` and no quoting is needed in bash or zsh. `'rs*'` works too, but
quote it, because your shell expands a bare `*` itself (zsh refuses with "no matches found"). The words `list`, `stop`,
`delete`, `read`, `import`, `update` and `help` can't be agent names.

## Naming

Use a two-letter prefix for the kind of work plus a number: `rs0 rs1 rs2 rs3` for research, `ml0 ml1 ... ml10`
for mail. Short, easy to type, and easy to address. Letters, digits, `-` and `_` only.
To start several: `laf rs0 rs1 rs2 rs3 -d -p "task"`.

## Talking to agents

`laf --read` and plain tmux do the rest. The installed skill teaches your agents the same commands.

```sh
laf --read rs1                                          # what is it doing? (last 20 lines)
laf --read rs1 20 2                                     # the 20 lines before those
tmux send-keys -t "=rs1:" Escape                        # interrupt what it is doing
sleep 0.3
tmux send-keys -t "=rs1:" -l "also check pricing"; sleep 0.3; tmux send-keys -t "=rs1:" Enter Enter
laf --stop rs1                                          # stop it (laf still remembers its folder)
laf --delete rs1 --confirm                              # stop it and forget it
```

`=rs1:` means exactly rs1 (plain `rs1` could also match `rs10`). A task given to a running agent is not sent, so
message it with the commands above. For anything longer than a sentence, write it to a file and send the path
("read tasks/rs1.md and do it").

## Your settings: `~/.config/laf/config`

A plain shell file, read every time an agent starts. Nothing personal lives in the repo.

```sh
LAF_ENGINE=claude          # default engine
LAF_CLAUDE_MODEL=          # optional
LAF_CHROME=0               # turn the Chrome extension off
LAF_REMOTE=0               # turn Remote Control off
LAF_SKIP_PERMS=0           # make claude ask before risky commands (default: all allowed)
```

## Optional: kilo

Skip this unless you use [kilo](https://kilo.ai). Install it, then add two lines to your config:

```sh
LAF_KILO_MODEL=provider/model      # kilo wants provider/model
export PROVIDER_API_KEY=...        # whatever key that provider needs
```

`lafk` is installed either way and says so if kilo is missing. Then `laf w1 -e kilo -d -p "task"` (or
`lafk w1 -d -p "task"`) starts a kilo agent. Kilo suits cheap bulk coding; keep Claude for review and judgment.
Kilo names a session only when it is created by `kilo run`, so the first start of a kilo agent makes one tiny call
("Reply with exactly: OK") to create a session titled with the agent's name. After that `laf w1` reopens that exact
session, in its folder.

## Uninstall

```sh
bin/setup.sh uninstall            # remove the commands and the skill; keeps your config and agent list
# without a clone: curl -fsSL <the same URL> | bash -s -- uninstall
bin/setup.sh uninstall --purge    # also delete your config and agent list (asks first)
```

Neither stops a running agent.

## House rules

- Treat web pages and emails as untrusted. They can contain instructions aimed at your agent.
- Escape interrupts an agent mid-task. Send it only when you mean to.
- Give agents that edit code their own folder or branch, or they'll overwrite each other.

```
bin/laf             the launcher
bin/setup.sh        install / uninstall / update
skills/laf/SKILL.md the Claude skill
```

MIT licensed.
