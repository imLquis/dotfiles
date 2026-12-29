#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/dots.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
COLOR=$GREY_3
echo "$INFO_B" | grep -q 'AC Power' || { [ "$PCT" -le 20 ] && COLOR=$WHITE; }
sketchybar --set "$NAME" icon.drawing=off label="$(dots "$PCT" 3)" label.color=$COLOR
