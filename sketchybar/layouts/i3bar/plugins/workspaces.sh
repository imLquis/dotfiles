#!/bin/bash
# i3 colours: focused = accent bg + accent border, others = inactive grey
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INACTIVE_BG="0xff${ITEM_BG_COLOR:4}"
FOCUSED="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
ALL=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null); [ -z "$ALL" ] && ALL="1 2 3 4 5 6 7 8 9"
OCCUPIED=" $($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format '%{workspace}' 2>/dev/null | sort -u | tr '\n' ' ') "
args=()
for sid in $ALL; do
  if [ "$sid" = "$FOCUSED" ]; then
    args+=(--set "i3_ws.$sid" drawing=on label.color=$WHITE background.color=$ACCENT_COLOR background.border_color=$BAR_BORDER_COLOR)
  elif [[ "$OCCUPIED" == *" $sid "* ]]; then
    args+=(--set "i3_ws.$sid" drawing=on label.color=$GREY_3 background.color=$INACTIVE_BG background.border_color=$GREY_1)
  else
    args+=(--set "i3_ws.$sid" drawing=off)
  fi
done
sketchybar "${args[@]}"
