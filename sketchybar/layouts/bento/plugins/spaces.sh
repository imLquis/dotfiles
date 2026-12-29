#!/bin/bash
# (No associative arrays: macOS ships bash 3.2.)
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/icon_map_fn.sh"
CHIP="$ITEM_BG_COLOR"; CHIP_FOCUS="0x40${GREY_4:4}"

FOCUSED="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
ALL=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null); [ -z "$ALL" ] && ALL="1 2 3 4 5 6 7 8 9"
WINDOWS="$($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format "%{workspace}%{tab}%{app-name}" 2>/dev/null)"

args=()
for sid in $ALL; do
  ic=""
  while IFS=$'\t' read -r ws app; do
    [ "$ws" = "$sid" ] || continue
    icon_map "$app"; ic+=" $icon_result"
  done <<< "$WINDOWS"
  ic="${ic# }"
  if [ -n "$ic" ]; then ldraw=on; ipr=3; else ldraw=off; ipr=8; fi

  if [ "$sid" = "$FOCUSED" ]; then
    args+=(--set "space.$sid" drawing=on background.color=$CHIP_FOCUS
           icon.color=$WHITE icon.padding_right=$ipr label="$ic" label.drawing=$ldraw label.color=$WHITE)
  elif [ -n "$ic" ]; then
    args+=(--set "space.$sid" drawing=on background.color=$CHIP
           icon.color=$GREY_3 icon.padding_right=$ipr label="$ic" label.drawing=on label.color=$GREY_3)
  else
    args+=(--set "space.$sid" drawing=off)
  fi
done
sketchybar --animate tanh 10 "${args[@]}"
