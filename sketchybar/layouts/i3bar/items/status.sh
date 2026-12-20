#!/bin/bash
# Rightmost first, like i3status' order reversed. One script fills them all.
sketchybar --add item i3_time right \
           --set i3_time update_freq=1 script="$LAYOUT_DIR/plugins/status.sh" \
           --subscribe i3_time system_woke volume_change power_source_change
sep i3_sep1; sketchybar --add item i3_bat right
sep i3_sep2; sketchybar --add item i3_vol right
sep i3_sep3; sketchybar --add item i3_mem right
sep i3_sep4; sketchybar --add item i3_cpu right
