#!/bin/bash
sketchybar --add event aerospace_workspace_change 2>/dev/null
# Nearest the notch first
sketchybar --add item h_l.pad_in q --set h_l.pad_in icon.drawing=off label.drawing=off padding_left=5 padding_right=5 \
           --add item h_l.app q \
           --set h_l.app icon.font="sketchybar-app-font:Regular:13.0" \
                         icon.color=$GREY_4 \
                         label.color=$GREY_3 \
                         label.max_chars=14 \
                         script="$LAYOUT_DIR/plugins/app.sh" \
           --subscribe h_l.app front_app_switched \
           --add item h_l.ws q \
           --set h_l.ws icon.drawing=off \
                        label.color=$WHITE \
                        script="$LAYOUT_DIR/plugins/ws.sh" \
                        click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace-back-and-forth" \
           --subscribe h_l.ws aerospace_workspace_change space_windows_change system_woke \
           --add item h_l.pad_out q --set h_l.pad_out icon.drawing=off label.drawing=off padding_left=5 padding_right=5
