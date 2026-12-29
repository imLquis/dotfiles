#!/bin/bash
# Click: lock the screen (display sleep; asks for the password if set to)
sketchybar --add item wb_power right \
           --set wb_power icon="⏻" icon.color=$ACC_RED icon.padding_right=12 label.drawing=off \
                          click_script="pmset displaysleepnow"
