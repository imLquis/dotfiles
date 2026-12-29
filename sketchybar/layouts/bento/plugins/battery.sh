#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && exit 0
case $PCT in
  9[0-9]|100) ICON=􀛨 ;; [6-8][0-9]) ICON=􀺸 ;; [3-5][0-9]) ICON=􀺶 ;; [1-2][0-9]) ICON=􀛩 ;; *) ICON=􀛪 ;;
esac
COLOR=$GREY_4
echo "$INFO_B" | grep -q 'AC Power' && ICON=􀢋
[ "$PCT" -le 20 ] && ! echo "$INFO_B" | grep -q 'AC Power' && COLOR=$WHITE
sketchybar --set "$NAME" icon="$ICON" icon.color=$COLOR label="$PCT%"
