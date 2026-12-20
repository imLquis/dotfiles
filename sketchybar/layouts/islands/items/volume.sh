#!/bin/bash
sketchybar --add item volume right \
           --set volume icon.font="SF Pro:Regular:14.0" \
                        icon.padding_left=10 \
                        label.color=$GREY_3 \
                        script="$LAYOUT_DIR/plugins/volume.sh" \
           --subscribe volume volume_change
