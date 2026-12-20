#!/bin/bash
WS="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}"
sketchybar --set "$NAME" label="$WS  ·"
