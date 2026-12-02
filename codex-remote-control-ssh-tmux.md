# Codex CLI — Remote Control via SSH + tmux

Since your company disabled Codex's remote control (the hosted/relay based flow), you can replicate the same
workflow locally with **SSH + tmux**: the agent runs inside a detached tmux session on the host machine, and you
connect to it over SSH, attach, detach, and re-attach at will.

## Architecture

```
SSH client ──> SSH server ──> tmux session ──> codex (agent)
```

- The **agent** runs on the host that has the Codex CLI installed and authenticated.
- The **tmux session** keeps the agent alive independently of any SSH connection.
- The **SSH session** is just the transport you use to attach/detach.

## Prerequisites (host machine)

```bash
# tmux
sudo apt install -y tmux        # Debian/Ubuntu
sudo dnf install -y tmux        # Fedora
brew install tmux               # macOS

# Codex CLI (install method may vary)
npm install -g @openai/codex    # or: curl -fsSL https://codex.ai/install.sh | sh
codex login                     # authenticate (API key / ChatGPT / whatever you use)

# SSH server must be running, port 22 open, key auth allowed
```

## Setup

1. **SSH access with keys** (from your local machine):

   ```bash
   ssh-copy-id user@host
   ```

2. **Start the Codex tmux session** (detached):

   ```bash
   ./codex-tmux.sh start
   # or manually:
   tmux new-session -d -s codex 'codex'
   ```

3. **Connect and attach**:

   ```bash
   ssh user@host
   ./codex-tmux.sh attach    # or: tmux attach -t codex
   ```

4. **Work, then detach** with `Ctrl+b d`. The session keeps running.

## Daily workflow

| Action | Command |
|---|---|
| Start agent session | `./codex-tmux.sh start` |
| Connect + attach | `ssh user@host` → `./codex-tmux.sh attach` |
| Detach | `Ctrl+b d` (inside tmux) |
| List sessions | `./codex-tmux.sh ls` |
| Stop session | `./codex-tmux.sh stop` |
| Resume last conversation | `./codex-tmux.sh resume` |

You can also drive the session without attaching, via `tmux send-keys`:

```bash
./codex-tmux.sh send "codex resume --last"
```

## Running with a specific model / flags

```bash
CODEX_TMUX_CMD="codex" CODEX_TMUX_ARGS="--model gpt-5" ./codex-tmux.sh start
```

Or manually:

```bash
tmux new-session -d -s codex 'codex --model gpt-5'
```

## Optional: auto-start on boot (systemd)

If you want the agent running at boot:

```bash
# copy the unit
sudo cp ./codex-tmux.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now codex-tmux.service
```

Adjust `ExecStart` path to wherever `codex` is installed on your host.

## Troubleshooting

- `no server running on /tmp/tmux-0/default` → no session running. Run `./codex-tmux.sh start`.
- `attach: No server running` → session was killed; start it again.
- Agent stuck / unresponsive → detach, then kill and restart:
  - from inside tmux: `Ctrl+b : respawn-pane -k`
  - or from SSH: `./codex-tmux.sh stop && ./codex-tmux.sh start`
- `Ctrl+C` / `Ctrl+Z` → tmux forwards these by default; they should reach codex normally.
- Scrolling back → tmux copy mode: `Ctrl+b [` (or `Ctrl+b PageUp`), quit with `q`.

## Notes

- With this setup the agent persists across SSH disconnects (detached session).
- Conversations are stored locally by codex (`~/.codex`); use `codex resume --last` to continue.
- This gives you the interactive control loop (attach / send / resume) that the disabled remote-control feature used to provide.
