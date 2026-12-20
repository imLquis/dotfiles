#!/bin/bash
[ "$SENDER" = "front_app_switched" ] || exit 0
sketchybar --set "$NAME" label="$(echo "$INFO" | tr '[:lower:]' '[:upper:]')"
