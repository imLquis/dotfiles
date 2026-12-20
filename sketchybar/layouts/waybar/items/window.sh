#!/bin/bash
sketchybar --add item wb_window left \
           --set wb_window icon.font="sketchybar-app-font:Regular:14.0" icon.color=$ACC_CYAN \
                           label.max_chars=28 \
                           script="$CONFIG_DIR/layouts/taskbar/plugins/app.sh" \
           --subscribe wb_window front_app_switched
