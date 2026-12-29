#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null
sketchybar --add item workspace left \
           --set workspace label.color=$WHITE \
                           script="$LAYOUT_DIR/plugins/workspace.sh" \
                           click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace-back-and-forth" \
           --subscribe workspace aerospace_workspace_change system_woke
