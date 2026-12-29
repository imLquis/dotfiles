#!/bin/bash
# Shared plugin also sets an app-font icon; only the name is drawn here.
sketchybar --add item front_app left \
           --set front_app icon.drawing=off \
                           script="$PLUGIN_DIR/front_app.sh" \
           --subscribe front_app front_app_switched
