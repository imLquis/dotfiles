#!/bin/bash
[ "$SENDER" = "front_app_switched" ] || exit 0
sketchybar --set "$NAME" icon="$("$CONFIG_DIR/plugins/icon_map_fn.sh" "$INFO")" label="$INFO"
