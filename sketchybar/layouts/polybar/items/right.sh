#!/bin/bash
sketchybar --add event music_change com.apple.Music.playerInfo
block pb_time right "󰥔" $ACC_MAGENTA
sketchybar --set pb_time update_freq=15 script="$LAYOUT_DIR/plugins/time.sh" --subscribe pb_time system_woke
block pb_date right "󰃭" $ACC_BLUE
block pb_battery right "󰁹" $ACC_GREEN
sketchybar --set pb_battery update_freq=120 script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe pb_battery system_woke power_source_change
block pb_volume right "󰕾" $ACC_ORANGE
sketchybar --set pb_volume script="$LAYOUT_DIR/plugins/volume.sh" --subscribe pb_volume volume_change
block ram right "󰍛" $ACC_YELLOW
sketchybar --set ram update_freq=15 script="$PLUGIN_DIR/ram.sh"
block cpu right "" $ACC_RED
sketchybar --set cpu update_freq=5 script="$PLUGIN_DIR/cpu.sh"
block media right "󰝚" $ACC_MAGENTA
sketchybar --set media drawing=off label.max_chars=24 scroll_texts=on script="$PLUGIN_DIR/media.sh" \
                       click_script="osascript -e 'tell application \"Music\" to playpause'" \
           --subscribe media music_change
