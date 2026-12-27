#!/bin/bash
# One island per workspace: its number and an icon for each app in it (one per app,
# however many windows). The focused island is filled brighter; empty, unfocused
# workspaces are hidden.
# (No associative arrays: macOS ships bash 3.2.)
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/icon_map_fn.sh"
ISLAND_COLOR="${ISLAND_COLOR:-0xe6${GREY_1:4}}" # same values as bar.sh
ISLAND_FOCUS="${ISLAND_FOCUS:-$GREY_2}"

FOCUSED="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
ALL=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null); [ -z "$ALL" ] && ALL="1 2 3 4 5 6 7 8 9"
WINDOWS="$($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format "%{workspace}%{tab}%{app-name}" 2>/dev/null)"

args=()
for sid in $ALL; do
  ic=""; seen="|"
  while IFS=$'\t' read -r ws app; do
    [ "$ws" = "$sid" ] || continue
    case "$seen" in *"|$app|"*) continue ;; esac
    seen+="$app|"
    icon_map "$app"; ic+=" $icon_result"
  done <<< "$WINDOWS"
  ic="${ic# }"

  if [ "$sid" != "$FOCUSED" ] && [ -z "$ic" ]; then
    args+=(--set "space.$sid" drawing=off)
    continue
  fi
  if [ "$sid" = "$FOCUSED" ]; then
    bg=$ISLAND_FOCUS; num=$WHITE; apps=$WHITE
  else
    bg=$ISLAND_COLOR; num=$GREY_3; apps=$GREY_4
  fi
  if [ -n "$ic" ]; then ldraw=on; ipr=3; else ldraw=off; ipr=10; fi
  args+=(--set "space.$sid" drawing=on background.color=$bg
         icon="$sid" icon.color=$num icon.padding_right=$ipr
         label="$ic" label.drawing=$ldraw label.color=$apps)
done
sketchybar "${args[@]}"
