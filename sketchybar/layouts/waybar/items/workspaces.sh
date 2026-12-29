#!/bin/bash
# One module holding all workspaces (bracket), Hyprland-style.
sketchybar --add event aerospace_workspace_change 2>/dev/null
WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
sketchybar --add item wb_ws_pad_l left --set wb_ws_pad_l width=6 background.drawing=off icon.drawing=off label.drawing=off
for sid in $WORKSPACES; do
  sketchybar --add item wb_ws."$sid" left \
             --set wb_ws."$sid" drawing=off icon.drawing=off label="$sid" \
                   padding_left=1 padding_right=1 label.padding_left=8 label.padding_right=8 \
                   background.color=$ACCENT_COLOR background.corner_radius=10 background.height=22 \
                   click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done
sketchybar --add item wb_ws_pad_r left --set wb_ws_pad_r width=6 background.drawing=off icon.drawing=off label.drawing=off \
           --add bracket wb_workspaces '/wb_ws.*/' \
           --set wb_workspaces background.color=$MODULE_BG background.corner_radius=14 background.height=30 \
           --add item wb_ws_watch left \
           --set wb_ws_watch width=0 background.drawing=off icon.drawing=off label.drawing=off \
                             script="$LAYOUT_DIR/plugins/workspaces.sh" \
           --subscribe wb_ws_watch space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/workspaces.sh"
