#!/bin/bash
# Apple Music: always the same width, long titles scroll. Stays while paused,
# hidden when Music is stopped or closed. Click: cover, song and artist, with
# previous / play-pause / next.
sketchybar --add event music_change com.apple.Music.playerInfo
sketchybar --add item media right \
           --set media drawing=off \
                       icon=􀑪 \
                       icon.color=$GREY_3 \
                       icon.padding_left=10 \
                       label.width=230 \
                       label.max_chars=30 \
                       label.padding_right=10 \
                       scroll_texts=on \
                       script="$LAYOUT_DIR/plugins/media.sh" \
                       click_script="$LAYOUT_DIR/plugins/popup.sh toggle media_island" \
           --subscribe media music_change

NP="$PLUGIN_DIR/nowplaying.sh"
ctl=(
  icon.font="SF Pro:Semibold:15.0"
  icon.padding_left=14
  icon.padding_right=14
  label.drawing=off
)
# Called by bar.sh once the island exists
media_popup() {
  sketchybar --add item media.song popup.media_island \
             --set media.song icon.drawing=off label.drawing=off width=250 \
                              padding_left=0 padding_right=4 \
                              background.drawing=on background.color=$TRANSPARENT \
                              background.image.drawing=on background.image.scale=0.5 \
                              click_script="open -a Music; $LAYOUT_DIR/plugins/popup.sh" \
             --add item media.prev popup.media_island \
             --set media.prev "${ctl[@]}" icon=􀊎 click_script="$NP prev" \
             --add item media.play popup.media_island \
             --set media.play "${ctl[@]}" icon=􀊆 click_script="$NP toggle" \
             --add item media.next popup.media_island \
             --set media.next "${ctl[@]}" icon=􀊐 icon.padding_right=20 click_script="$NP next"
}
