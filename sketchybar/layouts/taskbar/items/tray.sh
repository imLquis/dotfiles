#!/bin/bash
# Rightmost first: clock, then the tray group (battery, volume)
sketchybar --add item tb_clock right \
           --set tb_clock icon.drawing=off label.font="SF Pro:Semibold:13.0" label.color=$WHITE \
                          update_freq=15 script="$LAYOUT_DIR/plugins/clock.sh" \
           --subscribe tb_clock system_woke \
           --add item tb_date right \
           --set tb_date icon.drawing=off label.color=$GREY_3 label.padding_right=0 \
           --add item tb_battery right \
           --set tb_battery update_freq=120 script="$CONFIG_DIR/layouts/islands/plugins/battery.sh" \
                            icon.font="SF Pro:Regular:15.0" label.color=$GREY_3 \
           --subscribe tb_battery system_woke power_source_change \
           --add item tb_volume right \
           --set tb_volume script="$CONFIG_DIR/layouts/islands/plugins/volume.sh" label.color=$GREY_3 \
           --subscribe tb_volume volume_change \
           --add bracket tray tb_volume tb_battery \
           --set tray background.drawing=on background.color=0x1a${GREY_4:4} background.corner_radius=8 background.height=30
