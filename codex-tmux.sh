#!/usr/bin/env bash
# codex-tmux.sh — manage a tmux session running the Codex CLI.
#
# Replaces the need for Codex's hosted/relay remote control:
# the agent runs inside a detached tmux session on the host and is
# reached over SSH.
#
# Usage:
#   scripts/codex-tmux.sh start               Start detached codex session
#   scripts/codex-tmux.sh stop                Kill the codex session
#   scripts/codex-tmux.sh attach             Attach to the session (blocking)
#   scripts/codex-tmux.sh ls                  List sessions
#   scripts/codex-tmux.sh resume             Send "codex resume --last" to the session
#   scripts/codex-tmux.sh send <text>        Send text + Enter to the session
#
# Environment overrides:
#   CODEX_TMUX_SESSION  tmux session name (default: codex)
#   CODEX_TMUX_CMD      command to run (default: codex)
#   CODEX_TMUX_ARGS     extra args for the command (e.g. "--model gpt-5")

set -euo pipefail

SESSION="${CODEX_TMUX_SESSION:-codex}"
CMD="${CODEX_TMUX_CMD:-codex}"
ARGS="${CODEX_TMUX_ARGS:-}"

has_session() { tmux has-session -t "=$SESSION" 2>/dev/null; }

usage() {
  cat <<'EOF'
Usage: scripts/codex-tmux.sh <command>

Commands:
  start    Start a detached tmux session running Codex
  stop     Kill the tmux session
  attach   Attach to the tmux session (blocking)
  ls       List tmux sessions
  resume   Send "codex resume --last" into the session
  send     Send text + Enter into the session, e.g.: send "codex --model gpt-5"

Environment:
  CODEX_TMUX_SESSION  tmux session name (default: codex)
  CODEX_TMUX_CMD      command to run (default: codex)
  CODEX_TMUX_ARGS     extra args for the command
EOF
}

cmd="${1:-}"
[ $# -gt 0 ] && shift || true

case "$cmd" in
  start)
    if has_session; then
      echo "tmux session '${SESSION}' already exists." >&2
      tmux list-sessions
      exit 1
    fi
    tmux new-session -d -s "$SESSION" "$CMD $ARGS"
    echo "Started detached tmux session '${SESSION}'."
    tmux list-sessions
    ;;
  stop)
    if has_session; then
      tmux kill-session -t "$SESSION"
      echo "Killed tmux session '${SESSION}'."
    else
      echo "No tmux session '${SESSION}' found."
    fi
    ;;
  attach)
    if ! has_session; then
      echo "No tmux session '${SESSION}' running. Start it first: scripts/codex-tmux.sh start" >&2
      exit 1
    fi
    exec tmux attach-session -t "$SESSION"
    ;;
  ls)
    tmux ls
    ;;
  resume)
    if ! has_session; then
      echo "No tmux session '${SESSION}' running. Start it first: scripts/codex-tmux.sh start" >&2
      exit 1
    fi
    tmux send-keys -t "$SESSION" "codex resume --last" Enter
    echo "Sent 'codex resume --last' to session '${SESSION}'."
    ;;
  send)
    if ! has_session; then
      echo "No tmux session '${SESSION}' running. Start it first: scripts/codex-tmux.sh start" >&2
      exit 1
    fi
    tmux send-keys -t "$SESSION" "$*" Enter
    ;;
  help | -h | --help)
    usage
    ;;
  *)
    usage
    exit 1
    ;;
esac
