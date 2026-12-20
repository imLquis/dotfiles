#!/bin/bash
sketchybar --add item wb_battery right \
           --set wb_battery icon.color=$ACC_GREEN update_freq=120 \
                            script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe wb_battery system_woke power_source_change
