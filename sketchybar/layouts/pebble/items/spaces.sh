#!/bin/bash
# Workspace dots: a 6 px dot per workspace with windows, a 18 px pill for the
# focused one, 8 px apart. The pill slides when you switch. Click to switch.
# Each dot is sized by its icon width, not the item's width: with a fixed item
# width SketchyBar shifts the dot by its padding without making room for it, so
# neighbouring dots overlapped.
sketchybar --add event aerospace_workspace_change 2>/dev/null

sketchybar --add item ws_pad_l left --set ws_pad_l width=8 icon.drawing=off label.drawing=off

WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
for sid in $WORKSPACES; do
  sketchybar --add item space."$sid" left \
    --set space."$sid" drawing=off \
    padding_left=4 padding_right=4 \
    icon=" " icon.width=6 icon.padding_left=0 icon.padding_right=0 \
    label.drawing=off \
    background.drawing=on \
    background.height=6 \
    background.corner_radius=3 \
    background.color=$GREY_3 \
    click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done

sketchybar --add item ws_pad_r left --set ws_pad_r width=8 icon.drawing=off label.drawing=off \
  --add item space_watch left \
  --set space_watch width=0 icon.drawing=off label.drawing=off \
  script="$LAYOUT_DIR/plugins/spaces.sh" \
  --subscribe space_watch space_windows_change front_app_switched aerospace_workspace_change
"$LAYOUT_DIR/plugins/spaces.sh"
