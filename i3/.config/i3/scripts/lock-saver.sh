#!/usr/bin/env bash
set -euo pipefail

LOCK_IMG="${LOCK_IMG:-$HOME/dotfiles/assets/wallpapers/ktm2_lock.png}"
[ -f "$LOCK_IMG" ] || LOCK_IMG="$HOME/dotfiles/assets/wallpapers/ktm2.png"

exec /usr/bin/mpv \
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
  "$LOCK_IMG"
