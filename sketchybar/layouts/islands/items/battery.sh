#!/bin/bash
sketchybar --add item battery right \
           --set battery update_freq=120 \
                         icon.font="SF Pro:Regular:15.0" \
                         label.color=$GREY_3 \
                         label.padding_right=10 \
                         script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe battery system_woke power_source_change
