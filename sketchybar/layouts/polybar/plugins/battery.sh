#!/bin/bash
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
ICON="󰁹"; echo "$INFO_B" | grep -q 'AC Power' && ICON="󰂄"
sketchybar --set "$NAME" icon="$ICON" label="$PCT%"
