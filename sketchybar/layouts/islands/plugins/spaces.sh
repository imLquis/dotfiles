#!/bin/bash
# Each workspace with windows shows its app icons; the focused one gets a pill
# with its number. Empty, unfocused workspaces are hidden.
# (No associative arrays: macOS ships bash 3.2.)
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/icon_map_fn.sh"

FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}"
ALL=$(aerospace list-workspaces --all 2>/dev/null); [ -z "$ALL" ] && ALL="1 2 3 4 5 6 7 8 9"
WINDOWS="$(aerospace list-windows --all --format "%{workspace}%{tab}%{app-name}" 2>/dev/null)"

args=()
for sid in $ALL; do
  ic=""
  while IFS=$'\t' read -r ws app; do
    [ "$ws" = "$sid" ] || continue
    icon_map "$app"; ic+=" $icon_result"
  done <<< "$WINDOWS"
  ic="${ic# }"

  if [ "$sid" = "$FOCUSED" ]; then
    if [ -n "$ic" ]; then ipr=2; ldraw=on; else ipr=8; ldraw=off; fi
    args+=(--set "space.$sid" drawing=on background.drawing=on
           icon="$sid" icon.drawing=on icon.color=$WHITE icon.padding_left=8 icon.padding_right=$ipr
           label="$ic" label.drawing=$ldraw label.color=$WHITE label.padding_left=2 label.padding_right=8)
  elif [ -n "$ic" ]; then
    args+=(--set "space.$sid" drawing=on background.drawing=off icon.drawing=off
           label="$ic" label.drawing=on label.color=$GREY_3 label.padding_left=6 label.padding_right=6)
  else
    args+=(--set "space.$sid" drawing=off)
  fi
done
sketchybar "${args[@]}"
