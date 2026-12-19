#!/usr/bin/env bash
set -euo pipefail

launch_if_missing() {
  local pattern="$1"
  shift
  if ! pgrep -f "$pattern" >/dev/null 2>&1; then
    nohup "$@" >/dev/null 2>&1 &
  fi
}

launch_if_missing "brave-origin" brave-origin
launch_if_missing "helium-0\.23\.4\.1-x86_64_linux/helium" \
  /home/mili/Downloads/Applications-tarball/helium-0.23.4.1-x86_64_linux/helium-wrapper
launch_if_missing "^(/usr/bin/)?dolphin($| )" env QT_QPA_PLATFORMTHEME=kde dolphin
