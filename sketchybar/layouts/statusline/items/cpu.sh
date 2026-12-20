#!/bin/bash
sketchybar --add item cpu right \
           --set cpu icon=cpu \
                     update_freq=5 \
                     script="$PLUGIN_DIR/cpu.sh"
