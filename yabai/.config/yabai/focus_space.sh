#!/bin/bash

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

SPACE_INDEX="${1:-$YABAI_SPACE_INDEX}"
[ -z "$SPACE_INDEX" ] && exit 0

# Ignore stale space_changed events if focus already moved to another space
curr_space=$(yabai -m query --spaces --space 2>/dev/null | jq -r '.index // empty')
[ "$curr_space" != "$SPACE_INDEX" ] && exit 0

# Query the active/top managed visible window on this space (skipping already-focused check below)
win_info=$(yabai -m query --windows --space "$SPACE_INDEX" 2>/dev/null | jq -r '
  [.[] | select((."is-floating" == false) and (."is-minimized" == false) and (."is-hidden" == false) and (."app" != "Stats") and (."app" != "universalAccessAuthWarn") and (."role" != "AXHelpTag"))]
  | (map(select(."has-focus" == true))[0] // .[0])
  | if . then "\(.id) \(."has-focus")" else empty end
')

if [ -n "$win_info" ]; then
    read -r target_id has_focus <<< "$win_info"
    if [ -n "$target_id" ] && [ "$has_focus" != "true" ]; then
        yabai -m window --focus "$target_id" 2>/dev/null || true
    fi
fi
