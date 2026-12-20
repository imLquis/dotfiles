#!/bin/bash
sketchybar --add item cpu right \
           --set cpu icon="" icon.color=$ACC_BLUE update_freq=5 \
                     script="$PLUGIN_DIR/cpu.sh"
