#!/bin/bash
sketchybar --add item wb_clock center \
           --set wb_clock icon="󰥔" icon.color=$ACC_MAGENTA update_freq=15 \
                          script="$LAYOUT_DIR/plugins/clock.sh" \
           --subscribe wb_clock system_woke
