#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null
WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
for sid in $WORKSPACES; do
  sketchybar --add item space."$sid" left \
             --set space."$sid" drawing=off \
                   icon.drawing=off \
                   label="$sid" \
                   label.padding_left=6 \
                   label.padding_right=6 \
                   background.color=$GREY_4 \
                   background.corner_radius=0 \
                   background.height=18 \
                   click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done
sketchybar --add item space_watch left \
           --set space_watch width=0 icon.drawing=off label.drawing=off \
                             script="$LAYOUT_DIR/plugins/spaces.sh" \
           --subscribe space_watch space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/spaces.sh"
