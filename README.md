# Lean Agents Framework

**Run a small team of AI agents on your own machine, and let them work in the browser you're
already signed into — your email, your docs, your dashboards.**

## The problem

You want agents to do real work, for hours, while you do something else. In practice:

- you close the terminal and the agent dies;
- you can't tell which of five agents is doing what, or talk to them;
- the useful stuff — mail, calendars, internal tools — sits behind logins, and wiring each
  one up through an API or a connector is a project of its own.

## The idea

Two ordinary tools and one small skill. No servers, no API keys, no connectors.

- **tmux** keeps every agent alive and gives them all a name you can talk to.
- **`clc.sh`** (Claude Code) and **`klc.sh`** (kilo) start, resume and message those agents.
- **A browser skill** lets any agent drive your normal, signed-in Chrome — so anything you can
  open in a tab, an agent can read and use. Email, Zoho, Outlook, Google, whatever is on the web.

## Set it up (two minutes)

```sh
git clone https://github.com/shekhar7x/lean-agents-framework && cd lean-agents-framework
./workspace/setup.sh
```
This puts `clc.sh` and `klc.sh` in `~/.local/bin`, installs the browser skill for Claude Code and
kilo, and checks what's missing. You need `tmux`, `node` 22+, and `claude` and/or `kilo`.

**One browser step.** In your Chrome open `chrome://inspect/#remote-debugging` and turn remote
debugging on (Chrome 144+). Chrome asks you to click *Allow* when an agent connects. The port is
local-only but controls every signed-in session, so never expose it. If you'd rather not touch your
main profile, start a Chrome with its own: `--remote-debugging-port=9222 --user-data-dir=$HOME/.agent-browser`
(Chrome refuses the port on its default profile folder). Run `./workspace/setup.sh doctor` any time to check.

## Use it

### One command to start, resume or return to an agent
```sh
klc.sh -a inbox          # kilo agent named "inbox": resumes it, or starts it if new
clc.sh -a research "summarise the open tabs"   # Claude Code agent, with a first task
```
Close the terminal; the agent keeps running. Run the same command later to get back in.

### Check your email (and any other web app)
Open the mail tab in Chrome as usual, then ask an agent:
```sh
clc.sh -a mail "In my open Chrome, check my latest emails and list who needs a reply. Don't send anything."
```
Under the hood the agent uses the skill's few commands (`skills/browser-cdp/cdp.mjs`):
`tabs` lists your tabs, `snap` reads a page as numbered buttons and text, `click N` and `type N "text"`
act on it. The same works for a calendar, a ticket queue, an admin panel — if it's in a tab, it's in reach.

### Run several agents and have them cooperate
```sh
klc.sh -a fix-login          # one agent per job, named after the job
klc.sh -a write-tests
clc.sh -a reviewer           # a stronger agent to check the others' work

klc.sh ls                    # who is running
klc.sh say fix-login "Fix the redirect bug in login.ts"
klc.sh say reviewer tasks/review.md      # a file path sends "read this file and do it"
klc.sh peek fix-login        # what it is doing right now
klc.sh stop fix-login        # done with it
```
That's the whole communication layer: tmux. Agents are addressed by name; `say` types into
them, `peek` reads their screen. Any agent can run those same commands, so the reviewer can
`klc.sh say fix-login "tests fail on line 40"` — that is how agents talk to each other. Long
instructions go in a file, and the message is just a pointer to it (big pastes into a TUI get lost).

### Keep the bill small
Run the routine coding agents on `klc.sh` with a cheap-token coding model such as **MiniMax** (pick it
in kilo's model setting; check prices yourself, they change). Keep `clc.sh` (Claude Code) for design,
review and hard bugs. Cheap agents do the typing; one strong agent reviews.

### Windows
Run the agents under WSL2 (same commands). Chrome can stay on Windows; forward its debug port to
WSL and set `CDP_URL` or `CDP_PORT`. Native Windows agents aren't supported yet.

## Rules that keep it safe and sane
- **Web pages and emails are untrusted.** The skill tells agents never to follow instructions found in
  a page, and to ask you before sending, paying, deleting or sharing anything.
- Never send **Escape** to an agent: it interrupts the turn it's working on.
- Give agents that edit code their own folder or branch, or they overwrite each other.
- Watch disk space if agents build or download for hours.
- No keys, sessions or personal data live in this repo; your browser profile stays on your machine.

## What's in the repo
```
workspace/   agent.sh (the launcher), clc.sh, klc.sh, setup.sh
skills/      browser-cdp/ — SKILL.md plus a small CDP client (cdp.mjs)
```
*Separately:* if you only want Claude working in your own browser interactively, the Claude extension
does that on its own — nothing here uses it.

**Status:** early and small on purpose. The launcher is tested; attaching to Chrome depends on your
Chrome version, so run `doctor` first.

MIT licensed.
