#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && { sketchybar --set sb_bat drawing=off --set sb_bat_pct drawing=off; exit 0; }
if   [ "$PCT" -ge 85 ]; then ICON="󰁹"
elif [ "$PCT" -ge 60 ]; then ICON="󰂀"
elif [ "$PCT" -ge 40 ]; then ICON="󰁾"
elif [ "$PCT" -ge 20 ]; then ICON="󰁼"
else ICON="󰁺"; fi
COLOR=$ACC_GREEN
if echo "$INFO_B" | grep -q 'AC Power'; then ICON="󰂄"
elif [ "$PCT" -le 20 ]; then COLOR=$ACC_RED; fi
sketchybar --set sb_bat icon="$ICON" icon.color=$COLOR --set sb_bat_pct label="$PCT"
