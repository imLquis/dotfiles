#!/bin/bash
block pb_window left "󰖶" $ACC_CYAN
sketchybar --set pb_window label.max_chars=30 script="$LAYOUT_DIR/plugins/window.sh" \
           --subscribe pb_window front_app_switched
