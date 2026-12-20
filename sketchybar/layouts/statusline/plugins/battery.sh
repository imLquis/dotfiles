#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && exit 0
LABEL="$PCT%"; COLOR=$GREY_4
if echo "$INFO_B" | grep -q 'AC Power'; then LABEL="$PCT%+"
elif [ "$PCT" -le 20 ]; then COLOR=$WHITE; fi
sketchybar --set "$NAME" label="$LABEL" label.color=$COLOR
