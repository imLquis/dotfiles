#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null
sketchybar --add item sb_launcher left \
  --set sb_launcher icon="" icon.color=$ACCENT_COLOR label.drawing=off \
  \
  click_script="open -a Raycast 2>/dev/null || open -a 'Mission Control'"
gap sb_gap_t1 left 10

# Slots for the apps in the current workspace, filled by plugins/space.sh
SLOTS=8
for i in $(seq 1 $SLOTS); do
  sketchybar --add item sb_app.$i left \
    --set sb_app.$i drawing=off label.drawing=off \
    icon.font="sketchybar-app-font:Regular:15.0"

done
