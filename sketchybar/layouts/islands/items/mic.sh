#!/bin/bash
# Left-click: on/off and input devices. Right-click: mute.
# macOS sends no event for input volume changes, so this one polls.
sketchybar --add item mic right \
           --set mic icon.font="SF Pro:Regular:14.0" \
                     icon.padding_left=10 \
                     icon.padding_right=4 \
                     label.drawing=off \
                     "${ISLAND_POPUP[@]}" \
                     update_freq=3 \
                     script="$LAYOUT_DIR/plugins/mic.sh" \
                     click_script="$LAYOUT_DIR/plugins/audio_click.sh mic" \
           --subscribe mic system_woke mouse.exited.global
