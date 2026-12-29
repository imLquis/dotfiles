#!/bin/bash
sketchybar --add item hud_bat right \
           --set hud_bat icon=PWR update_freq=60 \
                         script="$LAYOUT_DIR/plugins/bat.sh" \
           --subscribe hud_bat system_woke power_source_change
