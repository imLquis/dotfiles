#!/bin/bash
# Square number blocks: focused = accent, occupied = surface, empty = hidden
sketchybar --add event aerospace_workspace_change 2>/dev/null
WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
for sid in $WORKSPACES; do
  sketchybar --add item pb_ws."$sid" left \
             --set pb_ws."$sid" drawing=off icon.drawing=off label="$sid" \
                   padding_left=0 padding_right=2 label.padding_left=10 label.padding_right=10 \
                   label.background.drawing=on label.background.height=22 label.background.corner_radius=0 \
                   click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done
sketchybar --add item pb_ws_watch left \
           --set pb_ws_watch width=6 icon.drawing=off label.drawing=off \
                             script="$LAYOUT_DIR/plugins/workspaces.sh" \
           --subscribe pb_ws_watch space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/workspaces.sh"
