#!/bin/bash

# Wallpaper-style clock: spaced-out "23 : 36" in white, small grey date beside it.
sketchybar --add item calendar right \
           --set calendar icon.drawing=off \
                          label.color=$WHITE \
                          label.padding_left=2 \
                          update_freq=15 \
                          script="$LAYOUT_DIR/plugins/calendar.sh" \
           --subscribe calendar system_woke \
           --add item date right \
           --set date icon.drawing=off \
                      label.color=$GREY_3 \
                      label.padding_right=8
