#!/usr/bin/env bash
# Usage: screenshot.sh [region|full]
# Saves a screenshot to ~/Pictures, copies it to the clipboard,
# sends a notification and restores focus to the previous window.

mode="${1:-region}"
dir="$HOME/Pictures"
file="$dir/screenshot-$(date +%Y%m%d-%H%M%S).png"

mkdir -p "$dir"

# Remember the focused window before the selection overlay appears
ADDR=$(hyprctl activewindow -j | jq -r '.address // empty')

if [ "$mode" = "region" ]; then
    # Select a region; exit quietly if the selection is cancelled (Esc)
    GEOM=$(slurp) || exit 0
    [ -z "$GEOM" ] && exit 0
    grim -g "$GEOM" "$file" || { notify-send "Screenshot failed"; exit 1; }
else
    grim "$file" || { notify-send "Screenshot failed"; exit 1; }
fi

wl-copy < "$file"
notify-send "Screenshot saved" "$file"

# Give the overlay a moment to disappear, then restore focus
sleep 0.1
[ -n "$ADDR" ] && hyprctl dispatch focuswindow "address:$ADDR"
