#!/bin/bash
sketchybar --add item wb_volume right \
           --set wb_volume icon.color=$ACC_ORANGE \
                           script="$LAYOUT_DIR/plugins/volume.sh" \
           --subscribe wb_volume volume_change
