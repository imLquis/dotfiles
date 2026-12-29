#!/bin/bash

sketchybar --add item battery right \
           --set battery update_freq=120 \
                         icon.font="$FONT:Regular:11.0" \
                         icon.color=$GREY_4 \
                         label.color=$GREY_3 \
                         padding_right=6 \
                         script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe battery system_woke power_source_change
