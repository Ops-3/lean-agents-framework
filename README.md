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
./workspace/setup.sh
```

That puts `clc.sh` and `klc.sh` on your path, installs the browser skill for both tools, and tells
you if anything is missing. Run `./workspace/setup.sh doctor` whenever something seems off.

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
isn't. Close the terminal. Come back tomorrow, run the same line, and you're in the same conversation.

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
klc.sh ls                                    # who's running?
klc.sh say fix-login "The redirect after login is broken"
klc.sh say reviewer tasks/review.md          # hand over a longer brief as a file
klc.sh peek fix-login                        # what is it doing right now?
klc.sh stop fix-login                        # thanks, you're done
```

### "Let the agents talk to each other"
They use the same commands you do. Tell the reviewer: *"When you find a problem, run
`klc.sh say fix-login "<what's wrong>"`."* Now the review loop runs without you in the middle.
Each agent has a name, and `say` is how you reach a name. That's the entire messaging system.

One tip that saves headaches: for anything longer than a sentence, put it in a file and `say` the
file's path. Pasting a long brief straight into an agent's screen often doesn't register.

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
workspace/   the launcher (agent.sh), clc.sh, klc.sh, setup.sh
skills/      browser-cdp (agents use your Chrome) and agent-cluster (an agent runs its own workers)
```

If you only want Claude to help in your browser while you watch, the Claude extension does that by
itself. It's a different tool and nothing here depends on it.

*Early and deliberately small. If it doesn't do what you need, the code is short enough to read in
five minutes and change.*

MIT licensed.
