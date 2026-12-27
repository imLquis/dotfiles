#!/bin/bash
# Workspace dots: ● focused, ○ has windows, empty ones hidden. Click to switch.
sketchybar --add event aerospace_workspace_change 2>/dev/null

WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
for sid in $WORKSPACES; do
  sketchybar --add item space."$sid" left \
             --set space."$sid" drawing=off \
                   padding_left=0 padding_right=0 \
                   icon.font="SF Pro:Regular:10.0" \
                   icon.padding_left=3 icon.padding_right=3 \
                   label.drawing=off \
                   click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done

sketchybar --add item space_watch left \
           --set space_watch width=0 icon.drawing=off label.drawing=off \
                             script="$LAYOUT_DIR/plugins/spaces.sh" \
           --subscribe space_watch space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/spaces.sh"
