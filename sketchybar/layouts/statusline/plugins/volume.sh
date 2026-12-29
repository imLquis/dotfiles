#!/bin/bash
[ "$SENDER" = "volume_change" ] || exit 0
if [ "$INFO" -eq 0 ]; then L="mute"; else L="$INFO%"; fi
sketchybar --set "$NAME" label="$L"
