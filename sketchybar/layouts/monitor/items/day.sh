#!/bin/bash
# Two text items side by side: the elapsed part bright, the rest dim.
sketchybar --add item day_done center \
           --set day_done icon="day" padding_right=0 label.padding_right=0 \
                          label.color=$GREY_4 update_freq=60 \
                          script="$LAYOUT_DIR/plugins/day.sh" \
           --subscribe day_done system_woke \
           --add item day_left center \
           --set day_left icon.drawing=off padding_left=0 label.padding_left=0 label.color=$GREY_1 \
           --add item day_pct center \
           --set day_pct icon.drawing=off label.color=$GREY_3
