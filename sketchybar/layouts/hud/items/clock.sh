#!/bin/bash
sketchybar --add item hud_time right \
           --set hud_time icon=T label.color=$WHITE update_freq=1 \
                          script="$LAYOUT_DIR/plugins/clock.sh" \
           --add item hud_date right \
           --set hud_date icon=D
