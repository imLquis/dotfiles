#!/bin/bash
# Focused workspace number, with a dot per other occupied workspace: "3 ··"
WS="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
OTHERS=$($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format '%{workspace}' 2>/dev/null | sort -u | grep -vx "$WS" | wc -l | tr -d ' ')
DOTS=""; for ((i = 0; i < OTHERS; i++)); do DOTS+="·"; done
sketchybar --set "$NAME" label="$WS${DOTS:+ $DOTS}"
