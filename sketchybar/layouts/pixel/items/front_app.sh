#!/bin/bash

sketchybar --add item front_app left \
  --set front_app background.drawing=off \
  icon.color=$GREY_4 \
  icon.font="sketchybar-app-font:Regular:13.0" \
  label.color=$GREY_4 \
  script="$PLUGIN_DIR/front_app.sh" \
  --subscribe front_app front_app_switched
