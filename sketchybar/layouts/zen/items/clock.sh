#!/bin/bash
sketchybar --add item clock right \
           --set clock label.color=$WHITE \
                       update_freq=15 \
                       script="$LAYOUT_DIR/plugins/clock.sh" \
                       click_script="sketchybar --set clock label=\"\$(date +'%A, %-d %B')\"" \
           --subscribe clock system_woke
