#!/bin/bash
# Click: the app's windows, to jump to one
sketchybar --add item front_app left \
           --set front_app icon.font="sketchybar-app-font:Regular:14.0" \
                           icon.padding_left=10 \
                           label.padding_right=10 \
                           script="$PLUGIN_DIR/front_app.sh" \
                           click_script="$LAYOUT_DIR/plugins/app_click.sh" \
           --subscribe front_app front_app_switched
