#!/bin/bash
sketchybar --add event music_change com.apple.Music.playerInfo
sketchybar --add item media right \
           --set media drawing=off \
                       icon=♪ \
                       label.color=$GREY_3 \
                       label.max_chars=32 \
                       scroll_texts=on \
                       padding_right=16 \
                       script="$PLUGIN_DIR/media.sh" \
                       click_script="osascript -e 'tell application \"Music\" to playpause'" \
           --subscribe media music_change
