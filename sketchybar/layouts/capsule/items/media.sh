#!/bin/bash
# Apple Music: note icon + "Title · Artist", scrolling when long. Hidden while
# nothing plays. Click for a glass popup with previous / play-pause / next.
sketchybar --add event music_change com.apple.Music.playerInfo

sketchybar --add item media left \
           --set media drawing=off \
                       icon=􀑪 \
                       icon.color=$GREY_3 \
                       label.max_chars=26 \
                       scroll_texts=on \
                       label.scroll_duration=150 \
                       popup.align=center \
                       script="$LAYOUT_DIR/plugins/media.sh" \
                       click_script="sketchybar --set media popup.drawing=toggle" \
           --subscribe media music_change mouse.exited.global

NP="$PLUGIN_DIR/nowplaying.sh"
ctl=(
  icon.font="SF Pro:Semibold:15.0"
  icon.padding_left=10
  icon.padding_right=10
  label.drawing=off
)
sketchybar --add item media.prev popup.media --set media.prev "${ctl[@]}" icon=􀊎 \
                 click_script="$NP prev" \
           --add item media.play popup.media --set media.play "${ctl[@]}" icon=􀊈 \
                 click_script="$NP toggle" \
           --add item media.next popup.media --set media.next "${ctl[@]}" icon=􀊐 \
                 click_script="$NP next"
