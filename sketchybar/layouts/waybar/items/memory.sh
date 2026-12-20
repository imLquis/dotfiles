#!/bin/bash
# The shared ram plugin only updates an item called "ram"
sketchybar --add item ram right \
           --set ram icon="󰍛" icon.color=$ACC_YELLOW update_freq=15 \
                     script="$PLUGIN_DIR/ram.sh"
