#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
ICON="󰁹"; COLOR=$ACC_GREEN
if echo "$INFO_B" | grep -q 'AC Power'; then ICON="󰂄"
elif [ "$PCT" -le 20 ]; then COLOR=$ACC_RED
elif [ "$PCT" -le 40 ]; then COLOR=$ACC_YELLOW; fi
sketchybar --set "$NAME" icon="$ICON" icon.color=$COLOR label="$PCT%"
