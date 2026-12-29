#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && { sketchybar --set "$NAME" label="AC" ; exit 0; }
STATE=DIS; COLOR=$GREY_4; BORDER=$GREY_1
if echo "$INFO_B" | grep -q 'AC Power'; then STATE=CHG
elif [ "$PCT" -le 20 ]; then STATE=LOW; COLOR=$WHITE; BORDER=$WHITE; fi
sketchybar --set "$NAME" label="$(printf '%03d' "$PCT")% $STATE" label.color=$COLOR background.border_color=$BORDER
