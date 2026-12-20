#!/bin/bash
sketchybar --add item hud_app left \
           --set hud_app icon=PROC label.max_chars=20 \
                         script="$LAYOUT_DIR/plugins/app.sh" \
           --subscribe hud_app front_app_switched
