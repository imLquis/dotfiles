#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null
WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
for sid in $WORKSPACES; do
  sketchybar --add item i3_ws."$sid" left \
             --set i3_ws."$sid" drawing=off label="$sid" \
                   padding_left=1 padding_right=1 label.padding_left=7 label.padding_right=7 \
                   background.drawing=on background.height=20 background.corner_radius=0 \
                   background.border_width=1 \
                   click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done
sketchybar --add item i3_mode left \
           --set i3_mode width=0 label.drawing=off \
                         script="$LAYOUT_DIR/plugins/workspaces.sh" \
           --subscribe i3_mode space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/workspaces.sh"
