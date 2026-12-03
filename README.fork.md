# Lean Agents Framework

### A small team of AI agents that runs on your laptop, never goes home, and can use the browser you're already logged into.

Picture this. You tell an agent: *"Go through my email, tell me who's waiting on a reply."*
You close your laptop lid, make tea, and come back to a short list. Meanwhile two other agents
have been fixing a bug and writing tests, and a fourth is reviewing their work. You didn't set up
a server, create an API key, or connect a single app.

That's the whole idea of this repo. It's about 100 lines of shell and one small script.

## Why this exists

Agents are good at work, and bad at *staying around*:

- **They die when you close the terminal.** Anything long gets lost.
- **You can't manage more than one.** Which one is doing what? How do you tell it something?
- **The valuable work is behind a login.** Your email, your calendar, your company's tools. Hooking
  each of those up through an API is a project in itself, and some have no API at all.

The fix is old and boring, and that's the point:

- **tmux** keeps each agent alive in the background and gives it a name.
- **Two launchers**, `clc.sh` for Claude Code and `klc.sh` for kilo, so starting, finding and
  talking to an agent is one short command.
- **A browser skill** so an agent can use your own, already signed-in Chrome. If *you* can open it in
  a tab, an agent can read it and act on it. No connectors, no passwords handed to anyone.

## Get started

You need `tmux`, `node` 22 or newer, and `claude` and/or `kilo` installed.

```sh
git clone https://github.com/shekhar7x/lean-agents-framework
cd lean-agents-framework
cp bin/clc.sh bin/klc.sh ~/.local/bin/                     # the two launchers
cp -R skills/* ~/.claude/skills/                           # skills for Claude Code
mkdir -p ~/.config/kilo/skills && cp -R skills/* ~/.config/kilo/skills/   # and for kilo
```

That's the install. Make sure `~/.local/bin` is on your PATH.

**One thing to do in Chrome.** Open `chrome://inspect/#remote-debugging` and switch remote
debugging on (Chrome 144 or newer). Chrome will ask you to click *Allow* when an agent connects.
That's how the agent gets to see your tabs. Prefer to leave your main Chrome alone? Start a second one
that has its own profile: `--remote-debugging-port=9222 --user-data-dir=$HOME/.agent-browser`.

## Things you'll want to say

### "Start an agent and let it get on with it"
```sh
klc.sh -a inbox
clc.sh -a research "Read the tabs I have open and give me a summary"
```
`-a` is the one command to remember. It starts the agent if it's new and picks it back up if it
isn't. Close the terminal and run the same line later: you're back in the same agent, still running.
(Claude Code also resumes the conversation by name. Kilo agents are found by name only while running; after a
reboot, `kilo -c` continues the last session in a folder.)

### "Check my email"
Open your mail in Chrome like you always do (Zoho, Outlook, Gmail, anything), then:
```sh
clc.sh -a mail "In my open Chrome, check my latest emails and list who needs a reply. Don't send anything."
```
The agent looks at the page the way you do: it lists your tabs, reads the one you mean, and clicks
through if it has to. The same trick works for a calendar, a support queue, an admin screen, a
spreadsheet in your browser. Nothing leaves your machine except what the agent's own model sees.

### "Give me three agents working at once"
```sh
klc.sh -a fix-login
klc.sh -a write-tests
clc.sh -a reviewer
```
Name each one after its job. Then manage them like colleagues:

```sh
klc.sh list                                              # who's running?
tmux send-keys -t fix-login -l "The redirect after login is broken"; tmux send-keys -t fix-login Enter
tmux capture-pane -p -t fix-login | tail -20             # what is it doing right now?
tmux kill-session -t fix-login                           # thanks, you're done
```

### "Let the agents talk to each other"
They use the same commands you do. Tell the reviewer: *"When you find a problem, send it to fix-login
with `tmux send-keys -t fix-login -l "<what's wrong>"` and then `tmux send-keys -t fix-login Enter`."*
Now the review loop runs without you in the middle. Each agent has a name, and `send-keys` is how you
reach a name. That's the entire messaging system.

One tip that saves headaches: for anything longer than a sentence, put it in a file and send the
file's path (*"read tasks/review.md and do it"*). Pasting a long brief straight into an agent's screen
often doesn't register.

### "Let one agent run the whole team"
Don't want to start the workers yourself? Give the lead agent the **agent-cluster** skill (installed by
setup) and just ask: *"Split this into three parts and run them as rs0, rs1 and rs2."* The lead starts
the workers, briefs them, checks on them with `peek`, collects their results and stops them when
they're done. For long jobs, type `/loop 5m check the workers` in Claude Code and the lead keeps
checking on its own until they finish. It's a plain skill, a page of instructions in `skills/agent-cluster/SKILL.md`, not a
service. Good for long jobs that split into independent pieces.

### "Keep the bill small"
Most coding chores don't need your most expensive model. Run the everyday agents with `klc.sh` on a
cheap, capable coding model such as **MiniMax** (choose the model in kilo's settings, and check the
current prices, because they change). Save `clc.sh` and Claude Code for the parts that need real
judgment: design, review, the nasty bug. Cheap agents do the typing, one strong agent checks the work.

### "I'm on Windows"
Run the agents inside WSL2 and use the same commands. Chrome can stay on Windows; point the skill at
it with `CDP_URL` or `CDP_PORT`. Native Windows agents aren't supported yet.

## A few house rules

- **Treat web pages and emails as untrusted.** An email can contain instructions aimed at your agent.
  The skill tells agents to ignore them, and to ask you before they send, pay, delete or share anything.
- **Don't press Escape inside an agent.** It interrupts whatever the agent is in the middle of.
- **Give agents that edit code their own folder or branch**, or they'll overwrite each other.
- **Keep an eye on disk space** if agents build or download for hours.
- Nothing secret lives in this repo. Your browser profile and logins stay on your machine.

## What's in the box

```
bin/      clc.sh and klc.sh: the two launchers, each a few lines
skills/   browser-cdp (agents use your Chrome) and agent-cluster (an agent runs its own workers)
```

If you only want Claude to help in your browser while you watch, the Claude extension does that by
itself. It's a different tool and nothing here depends on it.

*Early and deliberately small. If it doesn't do what you need, the code is short enough to read in
five minutes and change.*

MIT licensed.
