#!/bin/bash
# Apple logo "start button": opens Raycast if installed, else Spotlight (cmd-space)
sketchybar --add item launcher left \
           --set launcher icon=􀣺 icon.font="SF Pro:Semibold:16.0" icon.padding_left=10 icon.padding_right=10 \
                          label.drawing=off background.drawing=on background.color=0x26${GREY_4:4} \
                          click_script="open -a Raycast 2>/dev/null || osascript -e 'tell application \"System Events\" to keystroke space using command down'"
