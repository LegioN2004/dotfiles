#!/usr/bin/env bash
set -euo pipefail

LOCK_IMG="${LOCK_IMG:-$HOME/dotfiles/assets/wallpapers/ktm2.png}"
SUSPEND_AFTER_SEC="${LOCK_SUSPEND_AFTER_SEC:-600}"

# Suspend again after 10 min of no unlock; tick in 10s chunks so waking from an
# earlier sleep doesn't cause an immediate re-suspend.
(
  ticks=$((SUSPEND_AFTER_SEC / 10))
  for _ in $(seq 1 "$ticks"); do
    sleep 10
  done
  systemctl suspend
) &
SUSPEND_PID=$!

/usr/bin/mpv \
  --no-config \
  --no-input-terminal \
  --really-quiet \
  --no-stop-screensaver \
  --no-audio \
  --no-osc \
  --no-osd-bar \
  --input-default-bindings=no \
  --input-vo-keyboard=no \
  --keep-open=yes \
  --image-display-duration=inf \
  --wid="${XSCREENSAVER_WINDOW}" \
  "$LOCK_IMG" &
MPV_PID=$!

cleanup() {
  kill "$SUSPEND_PID" "$MPV_PID" 2>/dev/null || true
}
trap cleanup EXIT TERM INT

wait "$MPV_PID"
