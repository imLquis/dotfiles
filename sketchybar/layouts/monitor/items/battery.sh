#!/bin/bash
sketchybar --add item battery right \
           --set battery icon=bat update_freq=120 \
                         script="$CONFIG_DIR/layouts/statusline/plugins/battery.sh" \
           --subscribe battery system_woke power_source_change
