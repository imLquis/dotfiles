#!/bin/bash
WS="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
sketchybar --set "$NAME" label="$WS  ·"
