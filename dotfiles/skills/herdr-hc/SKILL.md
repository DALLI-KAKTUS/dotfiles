---
name: herdr-hc
description: >-
  Use Herdr Core (`hc`) to launch, steer, inspect, and wait on interactive AI coding
  agents (Claude Code, Codex, Hermes, agy, OpenCode) and long-running terminals across
  local Mac and remote SSH machines (including `vps`). Activate when delegating tasks to
  other AI terminals, reading or messaging live Herdr sessions, or running commands/editing
  files on a remote machine via `hc`.
---

# Herdr Core (`hc`) Multi-Machine Agent Orchestration

`hc` (`~/.local/bin/hc`) controls persistent terminals and interactive AI coding agents
across this Mac and configured SSH machines (`hc machine ls`, e.g. `vps`).

For the complete reference manual, read [references/hc-manual.md](./references/hc-manual.md)
or run `hc --skill` (always matches the installed `hc` version).

## Core Commands

```sh
# Inspect machines & live terminals across all machines
hc machine ls
hc ls --table
hc get <t>                          # observed status: idle | working | done | blocked | error

# Delegate to an interactive agent (ALWAYS use --bg; never one-shot print flags)
hc run --bg --name claude-fix --cwd ~/Documents/Workspace claude "Fix test X; report when done."
hc run --bg --name codex-fix --cwd ~/Documents/Workspace codex --no-daemon "Implement Y."

# Delegate on the VPS (`vps` machine -> returns address like vps/t4)
hc run --bg --on vps --name vps-codex bash -lc "sudo docker exec -it claude-box codex"
hc run --bg --on vps --name vps-claude bash -lc "sudo docker exec -it claude-box claude"
hc run --bg --on vps --name vps-hermes bash -lc "sudo docker exec -it -u hermes -e HOME=/opt/data hermes hermes --tui -c"

# Talk, wait (NEVER use sleep/polling), and collect output
hc send <t> "Next instruction"
hc wait <t>                         # wait until it stops working or exits
hc wait --children all              # wait for all child agents (one wait per tool call)
hc read --lines 100 <t>             # read terminal screen + scrollback
hc interrupt <t>                    # stop current turn without killing the process
hc kill <t>                         # terminate terminal

# Remote non-terminal commands & file edits
hc exec --on vps --cwd /opt/syncthing "sudo docker ps"
hc file read --on vps /path/to/file --offset 1 --limit 100
hc file edit --on vps /path/to/file --old 'exact text' --new 'replacement'
```

## Non-Negotiable Rules

1. **Always use `--bg` for agents** and run them interactively (never `claude -p` or one-shot
   print modes) so the user can watch or attach from Herdr.app / Herdr Mobile.
2. **Codex requires `--no-daemon`** when launched inside `hc`, otherwise its commands run
   outside `hc`.
3. **Never poll with `sleep`:** use a single `hc wait <t>` or `hc wait --children all` per
   tool call. Do not wrap `hc wait` in a shell loop.
4. **Verify launch delivery:** check `first_message.sent`; if `false`, run `hc read <t>`
   first (e.g., to inspect a trust prompt) before resending.
5. **Respect `blocked` status:** a `blocked` terminal is waiting on human approval or input;
   read its screen and ask the user rather than forcing past prompts with `send --force`.
6. **Never stop/restart the user's core:** never run `hc server stop` or `hc server restart`
   unless the user explicitly asks (it affects all terminals).
7. **PATH fallback:** if `hc` is not on `PATH` in a non-login shell, invoke `~/.local/bin/hc`.
8. **Security boundary:** VPS containers (`hermes`, `claude-box`) intentionally do NOT have
   `hc` or `docker.sock` access; multi-machine orchestration runs from the Mac (or host).
