#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="${HOME}/.local/state/i3-display-zoom"
STEP=0.1
MIN_SCALE=0.5   # 2x zoomed in
MAX_SCALE=1.0   # normal (no zoom)

mkdir -p "$(dirname "$STATE_FILE")"

OUT="$(xrandr --query | awk '/ connected primary/{print $1; exit}')"
if [ -z "$OUT" ]; then
  OUT="$(xrandr --query | awk '/ connected/{print $1; exit}')"
fi
[ -n "$OUT" ] || exit 1

CURRENT="1.0"
if [ -f "$STATE_FILE" ]; then
  CURRENT="$(cat "$STATE_FILE" 2>/dev/null || echo "1.0")"
fi

ACTION="${1:-reset}"
case "$ACTION" in
  in)
    NEXT="$(awk -v c="$CURRENT" -v s="$STEP" -v m="$MIN_SCALE" 'BEGIN { v = c - s; if (v < m) v = m; printf "%.1f", v }')"
    ;;
  out)
    NEXT="$(awk -v c="$CURRENT" -v s="$STEP" -v m="$MAX_SCALE" 'BEGIN { v = c + s; if (v > m) v = m; printf "%.1f", v }')"
    ;;
  reset)
    NEXT="1.0"
    ;;
  *)
    echo "Usage: $0 {in|out|reset}" >&2
    exit 1
    ;;
esac

echo "$NEXT" > "$STATE_FILE"
xrandr --output "$OUT" --scale "${NEXT}x${NEXT}"
