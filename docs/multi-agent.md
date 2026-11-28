# Get many things done at once, locally

You want several jobs running while you do something else. Each job is one agent in its own
tmux session, started and revived with the same command: `-a NAME`.

## "I want to hand off a pile of chores"
```sh
klc.sh -a fix-login
klc.sh -a write-tests
klc.sh -a update-docs
```
One agent per job, named after the job. Close the terminal and they keep running.
Come back with `klc.sh -a fix-login` — it resumes where that agent stopped.

## "I want to give an agent a task"
Write the task in a file, then send a one-line pointer. Long pastes into a TUI get lost.
```sh
echo "Fix the login redirect bug. Tests in tests/login. Reply DONE <summary> when finished." > tasks/fix-login.md
tmux send-keys -t fix-login -l "Read tasks/fix-login.md and do it."; tmux send-keys -t fix-login Enter
```

## "I want to know how they're doing"
```sh
tmux ls                                # who is running
tmux capture-pane -p -t fix-login | tail -20   # what it is doing now
```

## "I want an agent to use my browser"
Set it up once ([setup.md](setup.md)); every agent then has the browser skill.
Give browser jobs to one agent at a time so they don't fight over a tab.

## "I want to keep the bill small"
Most coding chores don't need the priciest model. Run the routine agents (`klc.sh`) on a
cheap-token coding model such as **MiniMax**, and keep a stronger model (`clc.sh`, Claude Code)
for the hard parts: design, review, tricky bugs. Pick the model in kilo's model setting or its
config file. Check current prices yourself — they change.

A split that works: cheap agents do the typing, one strong agent reviews what they produced.

## Rules of thumb
- **Never send Escape** to an agent — it interrupts the turn it is working on.
- Prefer one-line messages that point at a file over long pastes.
- Name agents after jobs, kill them when done: `tmux kill-session -t NAME`.
- Agents on the same folder can overwrite each other's edits; give each its own folder or branch.
- Watch disk space if agents run builds or downloads for hours.
