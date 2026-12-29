#!/bin/bash

# Apple Music broadcasts this distributed notification on every play/pause/stop/track change.
# (SketchyBar's built-in media_change relies on MediaRemote, which macOS no longer exposes.)
sketchybar --add event music_change com.apple.Music.playerInfo

sketchybar --add item media right \
           --set media label.color=$WHITE \
                       label.max_chars=30 \
                       icon.padding_left=0 \
                       scroll_texts=on \
                       icon=􀑪             \
                       icon.color=$WHITE   \
                       background.drawing=off \
                       drawing=off \
                       script="$PLUGIN_DIR/media.sh" \
                       click_script="osascript -e 'tell application \"Music\" to playpause'" \
           --subscribe media music_change
