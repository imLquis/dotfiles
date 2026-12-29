#!/bin/bash
# Active: wide accent pill. Occupied: number. Empty: hidden.
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
DARK_TEXT="0xff${BAR_COLOR:4}"
FOCUSED="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
ALL=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null); [ -z "$ALL" ] && ALL="1 2 3 4 5 6 7 8 9"
OCCUPIED=" $($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format '%{workspace}' 2>/dev/null | sort -u | tr '\n' ' ') "
args=()
for sid in $ALL; do
  if [ "$sid" = "$FOCUSED" ]; then
    args+=(--set "wb_ws.$sid" drawing=on background.drawing=on label.color=$DARK_TEXT label.padding_left=14 label.padding_right=14)
  elif [[ "$OCCUPIED" == *" $sid "* ]]; then
    args+=(--set "wb_ws.$sid" drawing=on background.drawing=off label.color=$GREY_3 label.padding_left=8 label.padding_right=8)
  else
    args+=(--set "wb_ws.$sid" drawing=off)
  fi
done
sketchybar "${args[@]}"
