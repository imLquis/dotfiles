#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null

# Every workspace is its own island: number + app icons (see plugins/spaces.sh)
WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
for sid in $WORKSPACES; do
  sketchybar --add item space."$sid" left \
             --set space."$sid" drawing=off \
                   padding_left=3 padding_right=3 \
                   icon.font="SF Pro:Bold:12.0" \
                   label.font="sketchybar-app-font:Regular:13.0" \
                   label.y_offset=-1 \
                   icon.padding_left=10 \
                   label.padding_left=3 label.padding_right=10 \
                   background.drawing=on \
                   background.color=$ISLAND_COLOR \
                   background.corner_radius=10 \
                   background.height=28 \
                   background.border_width=1 \
                   background.border_color=$ISLAND_BORDER \
                   click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done

sketchybar --add item space_watch left \
           --set space_watch width=0 icon.drawing=off label.drawing=off \
                             script="$LAYOUT_DIR/plugins/spaces.sh" \
           --subscribe space_watch space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/spaces.sh"
