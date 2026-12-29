#!/bin/bash
# Lights up the icon of the pop-up that is on screen
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
WM="$HOME/.config/sketchybar/plugins/wm.sh"

shown=" $("$WM" popup-visible | tr '\n' ' ') "
args=()
while IFS=$'\t' read -r slot _; do
  [ -n "$slot" ] || continue
  case "$shown" in *" $slot "*) color=$WHITE ;; *) color=$GREY_3 ;; esac
  args+=(--set "popup.$slot" icon.color=$color)
done < <("$WM" popups)
[ "${#args[@]}" -gt 0 ] && sketchybar "${args[@]}"
