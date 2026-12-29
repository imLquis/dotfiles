#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null
sketchybar --add item hud_ws left \
           --set hud_ws icon=WS label.color=$WHITE \
                        script="$LAYOUT_DIR/plugins/ws.sh" \
                        click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace-back-and-forth" \
           --subscribe hud_ws aerospace_workspace_change space_windows_change system_woke
