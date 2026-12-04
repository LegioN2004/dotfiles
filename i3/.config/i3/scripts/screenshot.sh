#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-full}"
DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/Screenshot_$(date +%Y-%m-%d_%H-%M-%S).png"

case "$MODE" in
  full)
    maim "$FILE"
    xclip -selection clipboard -t image/png -i "$FILE"
    notify-send "Screenshot Saved & Copied" "$FILE"
    ;;
  window)
    maim --window "$(xdotool getactivewindow)" "$FILE"
    xclip -selection clipboard -t image/png -i "$FILE"
    notify-send "Window Screenshot Saved & Copied" "$FILE"
    ;;
  select)
    maim --select "$FILE"
    xclip -selection clipboard -t image/png -i "$FILE"
    notify-send "Selection Screenshot Saved & Copied" "$FILE"
    ;;
  clip-full)
    maim | xclip -selection clipboard -t image/png
    notify-send "Screenshot Copied" "Full screen copied to clipboard"
    ;;
  clip-window)
    maim --window "$(xdotool getactivewindow)" | xclip -selection clipboard -t image/png
    notify-send "Window Screenshot Copied" "Active window copied to clipboard"
    ;;
  clip-select)
    maim --select | xclip -selection clipboard -t image/png
    notify-send "Selection Screenshot Copied" "Selection copied to clipboard"
    ;;
  *)
    echo "Usage: $0 {full|window|select|clip-full|clip-window|clip-select}" >&2
    exit 1
    ;;
esac
