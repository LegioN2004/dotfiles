#!/usr/bin/env bash
set -euo pipefail

if [ "$(dunstctl is-paused)" = "true" ]; then
  dunstctl set-paused false
  notify-send -a "Do Not Disturb" -u low "Do Not Disturb: OFF" "Notifications resumed"
else
  notify-send -a "Do Not Disturb" -u low "Do Not Disturb: ON" "Notifications muted"
  sleep 1.5
  dunstctl set-paused true
fi
