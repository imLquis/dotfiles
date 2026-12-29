#!/bin/bash
# ● focused   ◉ has windows   ○ empty  (all 9 always shown, like a pager)
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
FOCUSED="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
ALL=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null); [ -z "$ALL" ] && ALL="1 2 3 4 5 6 7 8 9"
OCCUPIED=" $($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format '%{workspace}' 2>/dev/null | sort -u | tr '\n' ' ') "
args=()
for sid in $ALL; do
  if [ "$sid" = "$FOCUSED" ]; then args+=(--set "space.$sid" label="●" label.color=$WHITE)
  elif [[ "$OCCUPIED" == *" $sid "* ]]; then args+=(--set "space.$sid" label="◉" label.color=$GREY_3)
  else args+=(--set "space.$sid" label="○" label.color=$GREY_2); fi
done
sketchybar "${args[@]}"
