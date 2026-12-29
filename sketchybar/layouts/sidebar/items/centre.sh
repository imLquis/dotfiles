#!/bin/bash
# Workspace pager, like the taskbar's dots but stacked
WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
[ -z "$WORKSPACES" ] && WORKSPACES="1 2 3 4 5 6 7 8 9"
for sid in $WORKSPACES; do
  sketchybar --add item sb_dot."$sid" center \
             --set sb_dot."$sid" icon.drawing=off label="○" \
                   label.font="SF Pro:Regular:13.0" label.color=$GREY_2 \
                   padding_left=1 padding_right=1 \
                   click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done
# Invisible watcher that redraws the app slots and the pager
sketchybar --add item sb_space_watch center \
           --set sb_space_watch icon.drawing=off label.drawing=off \
                                padding_left=0 padding_right=0 \
                                script="$LAYOUT_DIR/plugins/space.sh" \
           --subscribe sb_space_watch space_windows_change front_app_switched aerospace_workspace_change system_woke
"$LAYOUT_DIR/plugins/space.sh"
