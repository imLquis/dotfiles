#!/bin/bash
# One script updates both CPU and MEM every 3 s
sketchybar --add item hud_mem right \
           --set hud_mem icon=MEM \
           --add item hud_cpu right \
           --set hud_cpu icon=CPU update_freq=3 \
                         script="$LAYOUT_DIR/plugins/sys.sh"
