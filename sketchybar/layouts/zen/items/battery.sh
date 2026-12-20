#!/bin/bash
sketchybar --add item battery right \
           --set battery drawing=off \
                         update_freq=120 \
                         script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe battery system_woke power_source_change
