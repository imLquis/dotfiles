#!/bin/bash
# Right side, rightmost first: clock, battery, volume.
sketchybar --add item calendar right \
           --set calendar icon.drawing=off \
                          label.color=$WHITE \
                          label.font="SF Pro:Semibold:12.0" \
                          update_freq=15 \
                          script="$LAYOUT_DIR/plugins/calendar.sh" \
           --subscribe calendar system_woke \
           --add item gap_r1 right --set gap_r1 width=10 icon.drawing=off label.drawing=off \
           --add item battery right \
           --set battery update_freq=120 \
                         icon.font="SF Pro:Regular:14.0" \
                         label.color=$GREY_3 \
                         script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe battery system_woke power_source_change \
           --add item volume right \
           --set volume icon.font="SF Pro:Regular:13.0" \
                        label.color=$GREY_3 \
                        script="$LAYOUT_DIR/plugins/volume.sh" \
           --subscribe volume volume_change
