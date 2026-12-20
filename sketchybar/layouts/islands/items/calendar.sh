#!/bin/bash
sketchybar --add item calendar right \
           --set calendar icon=􀧞 \
                          icon.color=$GREY_3 \
                          icon.padding_left=10 \
                          label.color=$WHITE \
                          label.padding_right=10 \
                          update_freq=15 \
                          script="$LAYOUT_DIR/plugins/calendar.sh" \
           --subscribe calendar system_woke
