#!/bin/bash
sketchybar --add event music_change com.apple.Music.playerInfo
sketchybar --add item h_r.pad_in e --set h_r.pad_in width=10 icon.drawing=off label.drawing=off \
           --add item h_r.clock e \
           --set h_r.clock icon.drawing=off \
                           label.color=$WHITE \
                           update_freq=15 \
                           script="$LAYOUT_DIR/plugins/clock.sh" \
           --subscribe h_r.clock system_woke \
           --add item h_r.battery e \
           --set h_r.battery update_freq=120 \
                             script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe h_r.battery system_woke power_source_change \
           --add item h_r.music e \
           --set h_r.music drawing=off icon=♪ icon.color=$GREY_3 label.color=$GREY_3 \
                           label.max_chars=16 scroll_texts=on \
                           script="$PLUGIN_DIR/media.sh" \
                           click_script="osascript -e 'tell application \"Music\" to playpause'" \
           --subscribe h_r.music music_change \
           --add item h_r.pad_out e --set h_r.pad_out width=10 icon.drawing=off label.drawing=off
