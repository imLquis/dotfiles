#!/bin/bash
[ "$SENDER" = "volume_change" ] || exit 0
if [ "$INFO" -eq 0 ]; then sketchybar --set "$NAME" icon="󰝟" label="mute"
else sketchybar --set "$NAME" icon="󰕾" label="$INFO%"; fi
