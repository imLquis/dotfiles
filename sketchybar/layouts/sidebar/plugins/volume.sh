#!/bin/bash
[ "$SENDER" = "volume_change" ] || exit 0
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
if [ "$INFO" -eq 0 ]; then
  sketchybar --set sb_vol icon="󰝟" icon.color=$GREY_2 --set sb_vol_pct label="0"
else
  sketchybar --set sb_vol icon="󰕾" icon.color=$ACC_ORANGE --set sb_vol_pct label="$INFO"
fi
