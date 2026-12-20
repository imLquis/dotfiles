#!/bin/bash
# Only visible when it matters: charging, or at 20% and below.
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
if echo "$INFO_B" | grep -q 'AC Power'; then
  [ "$PCT" -ge 100 ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
  sketchybar --set "$NAME" drawing=on label="charging $PCT%" label.color=$GREY_3
elif [ "$PCT" -le 20 ]; then
  sketchybar --set "$NAME" drawing=on label="battery $PCT%" label.color=$WHITE
else
  sketchybar --set "$NAME" drawing=off
fi
