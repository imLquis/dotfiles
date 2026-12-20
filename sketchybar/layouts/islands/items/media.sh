#!/bin/bash
sketchybar --add event music_change com.apple.Music.playerInfo
sketchybar --add item media right \
           --set media drawing=off \
                       icon=􀑪 \
                       icon.color=$GREY_3 \
                       icon.padding_left=10 \
                       label.max_chars=30 \
                       label.padding_right=10 \
                       scroll_texts=on \
                       script="$PLUGIN_DIR/media.sh" \
                       click_script="osascript -e 'tell application \"Music\" to playpause'" \
           --subscribe media music_change
