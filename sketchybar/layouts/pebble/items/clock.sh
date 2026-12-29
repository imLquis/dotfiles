#!/bin/bash
# Clock pebble: volume icon, battery icon, date and time, always shown.
# Right items stack leftwards, so the clock is added first:
#   [ volume  battery  Thu 18 Dec  14:02 ]
sketchybar --add item clk.time right \
           --set clk.time icon.drawing=off \
                          label.color=$WHITE \
                          label.font="SF Pro:Semibold:12.0" \
                          label.padding_left=4 label.padding_right=10 \
                          update_freq=15 \
                          script="$LAYOUT_DIR/plugins/clock.sh" \
           --subscribe clk.time system_woke \
           --add item clk.date right \
           --set clk.date icon.drawing=off label.color=$GREY_3 \
                          label.padding_left=4 label.padding_right=2 \
           --add item clk.battery right \
           --set clk.battery update_freq=120 \
                             icon.font="SF Pro:Regular:13.0" \
                             icon.padding_left=4 icon.padding_right=4 \
                             label.drawing=off \
                             script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe clk.battery system_woke power_source_change \
           --add item clk.volume right \
           --set clk.volume icon.font="SF Pro:Regular:12.0" \
                            icon.padding_left=10 icon.padding_right=4 \
                            label.drawing=off \
                            script="$LAYOUT_DIR/plugins/volume.sh" \
           --subscribe clk.volume volume_change system_woke
