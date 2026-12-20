#!/bin/bash
# Shared plugin also sets an icon; it's just not drawn here.
sketchybar --add item front_app left \
           --set front_app label.padding_left=0 \
                           script="$PLUGIN_DIR/front_app.sh" \
           --subscribe front_app front_app_switched
