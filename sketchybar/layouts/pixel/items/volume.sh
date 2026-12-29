#!/bin/bash

sketchybar --add item volume right \
           --set volume script="$LAYOUT_DIR/plugins/volume.sh" \
                        icon.font="$FONT:Regular:11.0" \
                        icon.color=$GREY_4 \
                        label.color=$GREY_3 \
                        padding_left=6 \
           --subscribe volume volume_change
