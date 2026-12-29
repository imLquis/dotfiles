#!/bin/bash
# "03 /05": focused workspace and how many workspaces hold windows
WS="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
N=$($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format '%{workspace}' 2>/dev/null | sort -u | wc -l | tr -d ' ')
if [[ "$WS" =~ ^[0-9]+$ ]]; then WS=$(printf '%02d' "$WS"); fi
sketchybar --set "$NAME" label="$WS /$(printf '%02d' "${N:-0}")"
