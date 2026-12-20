#!/bin/bash
sketchybar --add item clock right \
           --set clock icon.drawing=off label.color=$WHITE update_freq=15 \
                       script="$CONFIG_DIR/layouts/statusline/plugins/clock.sh" \
           --subscribe clock system_woke
