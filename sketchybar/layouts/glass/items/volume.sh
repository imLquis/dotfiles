#!/bin/bash

sketchybar --add item volume right \
           --set volume script="$LAYOUT_DIR/plugins/volume.sh" \
           --subscribe volume volume_change \
