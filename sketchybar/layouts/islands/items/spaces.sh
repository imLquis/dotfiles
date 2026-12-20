#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null

# Small invisible paddings so the first/last workspace pill isn't flush with the island edge
sketchybar --add item space_pad_l left --set space_pad_l width=3 icon.drawing=off label.drawing=off

WORKSPACES=$(aerospace list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
for sid in $WORKSPACES; do
  sketchybar --add item space."$sid" left \
             --set space."$sid" drawing=off \
                   padding_left=1 padding_right=1 \
                   icon.font="SF Pro:Bold:12.0" \
                   label.font="sketchybar-app-font:Regular:13.0" \
                   label.y_offset=-1 \
                   background.color=$ISLAND_FOCUS \
                   background.corner_radius=7 \
                   background.height=22 \
                   click_script="aerospace workspace $sid"
done

sketchybar --add item space_pad_r left --set space_pad_r width=3 icon.drawing=off label.drawing=off \
           --add item space_watch left \
           --set space_watch width=0 icon.drawing=off label.drawing=off \
                             script="$LAYOUT_DIR/plugins/spaces.sh" \
           --subscribe space_watch space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/spaces.sh"
