#!/bin/bash
# Pop-up island: an icon for each OmniWM pop-up app (popup lines in omniwm/init.luau).
# Click shows or hides it, like its shortcut. Left out when there are none (AeroSpace).
WM="$HOME/.config/sketchybar/plugins/wm.sh"
source "$PLUGIN_DIR/icon_map_fn.sh"

slots=()
while IFS=$'\t' read -r slot id; do
  [ -n "$slot" ] || continue
  # The icon font goes by app name, which is the name of the .app
  app=$(mdfind "kMDItemCFBundleIdentifier == '$id'" | grep '\.app$' | head -1)
  icon_map "$(basename "${app:-$id}" .app)"
  sketchybar --add item popup."$slot" left \
             --set popup."$slot" label.drawing=off \
                   padding_left=0 padding_right=0 \
                   icon="$icon_result" \
                   icon.font="sketchybar-app-font:Regular:13.0" \
                   icon.y_offset=-1 \
                   icon.color=$GREY_3 \
                   icon.padding_left=8 icon.padding_right=8 \
                   click_script="$WM popup $slot $id"
  slots+=("$slot")
done < <("$WM" popups)

if [ "${#slots[@]}" -gt 0 ]; then
  sketchybar --add item popup_watch left \
             --set popup_watch width=0 icon.drawing=off label.drawing=off \
                               script="$LAYOUT_DIR/plugins/popups.sh" \
             --subscribe popup_watch front_app_switched aerospace_workspace_change
  island popup_island '/popup\..*/'
  gap gap_popup left
  sketchybar --move gap_popup before popup."${slots[0]}"
  "$LAYOUT_DIR/plugins/popups.sh"
fi
