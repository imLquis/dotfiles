#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null
WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
# "q" items stack outwards from the notch, so add them in reverse: 1 ends up leftmost.
# Space next to the notch comes from notch_width in bar.sh (fixed-width spacer
# items don't push "q" items outwards).
for sid in $(printf '%s\n' $WORKSPACES | sort -rn); do
  sketchybar --add item space."$sid" q \
             --set space."$sid" icon.drawing=off label="○" \
                   label.font="SF Pro:Regular:15.0" \
                   padding_left=0 padding_right=0 label.padding_left=5 label.padding_right=5 \
                   click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done
sketchybar --add item space_watch q \
           --set space_watch width=0 icon.drawing=off label.drawing=off \
                             script="$LAYOUT_DIR/plugins/spaces.sh" \
           --subscribe space_watch space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/spaces.sh"
