#!/bin/bash
sketchybar --add item wb_launcher left \
           --set wb_launcher icon="" icon.color=$ACCENT_COLOR icon.padding_right=12 \
                             label.drawing=off \
                             click_script="open -a Raycast 2>/dev/null || open -a 'Mission Control'"
