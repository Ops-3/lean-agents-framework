# Mode 2 — `clc.sh` / `klc.sh` + CDP skill

Terminal agents (Claude Code or kilo) in tmux, each able to use your running,
signed-in browser through the `browser-cdp` skill.

## Setup
```sh
./workspace/setup.sh      # links clc.sh/klc.sh, installs the skill, runs doctor
```

## Browser (once)
The skill attaches to your normal, running Chrome. Pick one:

**A. Switch it on in Chrome (Chrome 144+, recommended).** Open `chrome://inspect/#remote-debugging`
and enable remote debugging. Chrome asks you to click Allow when an agent connects.
The skill finds the connection through the `DevToolsActivePort` file in your Chrome profile.

**B. Start Chrome with a debug port.** Chrome 136+ refuses this on its default profile folder,
so give it its own (sign in to your sites once):
```sh
open -na "Google Chrome" --args --remote-debugging-port=9222 --user-data-dir="$HOME/.agent-browser"
```
Either way the port is localhost-only and gives full control of every signed-in session:
never expose it. `./workspace/setup.sh doctor` checks that the skill can attach.
Override with `CDP_URL`, `CDP_PROFILE` or `CDP_PORT` if needed.

## Run agents
```sh
clc.sh -n research "summarise my open tabs"   # new Claude Code agent in tmux "research"
klc.sh -n inbox                               # new kilo agent in tmux "inbox"
clc.sh -a research                            # attach / resume
tmux send-keys -t research -l "check the March invoices"; tmux send-keys -t research Enter
```
tmux is the local message bus: `send-keys` to talk to an agent, `capture-pane -p` to
read it. Never send Escape — it interrupts the agent's turn. For long instructions,
write a file and send a one-line pointer to it.

## Windows
Use WSL2 for the agents. The browser can stay native on Windows: forward its port
(`netsh interface portproxy` or Chrome on `0.0.0.0` behind a firewall rule) and set
`CDP_PORT`/host accordingly. Native-Windows agents are out of scope for now.
