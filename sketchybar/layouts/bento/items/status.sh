#!/bin/bash
# Right chips, rightmost first: clock, battery, volume, memory, cpu.
chip=(background.drawing=on padding_left=3 padding_right=3)
sketchybar --add item calendar right \
           --set calendar "${chip[@]}" icon.drawing=off \
                          label.color=$WHITE label.font="SF Pro:Semibold:12.0" \
                          label.padding_left=10 label.padding_right=10 \
                          update_freq=15 script="$LAYOUT_DIR/plugins/calendar.sh" \
           --subscribe calendar system_woke \
           --add item battery right \
           --set battery "${chip[@]}" update_freq=120 \
                         icon.font="SF Pro:Regular:14.0" label.color=$GREY_3 \
                         script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe battery system_woke power_source_change \
           --add item volume right \
           --set volume "${chip[@]}" icon.font="SF Pro:Regular:13.0" label.color=$GREY_3 \
                        script="$LAYOUT_DIR/plugins/volume.sh" \
           --subscribe volume volume_change \
           --add item ram right \
           --set ram "${chip[@]}" update_freq=10 icon=􀫦 icon.color=$GREY_3 label.color=$GREY_3 \
                     script="$PLUGIN_DIR/ram.sh" \
           --add item cpu right \
           --set cpu "${chip[@]}" update_freq=10 icon=􀧓 icon.color=$GREY_3 label.color=$GREY_3 \
                     script="$PLUGIN_DIR/cpu.sh"
