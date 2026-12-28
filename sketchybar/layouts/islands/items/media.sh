#!/bin/bash
# Apple Music: always the same width, long titles scroll. Stays while paused,
# hidden when Music is stopped or closed. Click: previous / play-pause / next.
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
                       "${ISLAND_POPUP[@]}" \
                       popup.align=center \
                       popup.horizontal=on \
                       script="$LAYOUT_DIR/plugins/media.sh" \
                       click_script="$LAYOUT_DIR/plugins/popup.sh toggle media" \
           --subscribe media music_change mouse.exited.global

NP="$PLUGIN_DIR/nowplaying.sh"
ctl=(
  icon.font="SF Pro:Semibold:15.0"
  icon.padding_left=14
  icon.padding_right=14
  label.drawing=off
)
sketchybar --add item media.prev popup.media \
           --set media.prev "${ctl[@]}" icon=􀊎 click_script="$NP prev" \
           --add item media.play popup.media \
           --set media.play "${ctl[@]}" icon=􀊆 click_script="$NP toggle" \
           --add item media.next popup.media \
           --set media.next "${ctl[@]}" icon=􀊐 click_script="$NP next"
