#!/bin/bash
sketchybar --add item tb_app left \
           --set tb_app icon.font="sketchybar-app-font:Regular:15.0" label.max_chars=24 \
                        script="$LAYOUT_DIR/plugins/app.sh" \
           --subscribe tb_app front_app_switched
