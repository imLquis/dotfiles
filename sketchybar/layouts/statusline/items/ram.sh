#!/bin/bash
# Shared plugins/ram.sh always updates the item named "ram".
sketchybar --add item ram right \
           --set ram icon=mem \
                     update_freq=15 \
                     script="$PLUGIN_DIR/ram.sh"
