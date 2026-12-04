#!/usr/bin/env bash
set -euo pipefail

# Launch core workspace apps (Kitty, Brave Origin, Emacs) if not already running.
# Invoked from Rofi via "Start Workspace Apps".

launch_if_missing() {
  local proc_pattern="$1"
  shift
  if ! pgrep -x "$proc_pattern" >/dev/null 2>&1; then
    nohup "$@" >/dev/null 2>&1 &
  fi
}

launch_if_missing "kitty" kitty
launch_if_missing "brave-origin" brave-origin
launch_if_missing "emacs" emacs

if command -v notify-send >/dev/null 2>&1; then
  notify-send "Workspace Apps" "Launched Kitty, Brave Origin, and Emacs"
fi
