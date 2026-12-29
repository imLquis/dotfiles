#!/bin/bash
# Apple Music pebble: round cover + "Title · Artist". Appears when a track
# starts, fades out 3 s after pause. Hover: progress line and controls appear.
# Scroll on it: Music's volume. Click the title: play / pause.
sketchybar --add event music_change com.apple.Music.playerInfo

NP="$PLUGIN_DIR/nowplaying.sh"
SCRIPT="$LAYOUT_DIR/plugins/media.sh"
hidden_ctl=(
  drawing=off
  icon.font="SF Pro:Semibold:12.0"
  icon.padding_left=4
  icon.padding_right=4
  label.drawing=off
)

sketchybar --add item np.art left \
           --set np.art drawing=off \
                        width=18 \
                        padding_left=6 padding_right=0 \
                        icon.drawing=off label.drawing=off \
                        background.drawing=on \
                        background.color=$TRANSPARENT \
                        background.image.scale=0.28 \
                        background.image.corner_radius=9 \
                        script="$SCRIPT" \
           --subscribe np.art mouse.entered mouse.scrolled \
           \
           --add item np.label left \
           --set np.label drawing=off \
                          icon.drawing=off \
                          label.max_chars=28 \
                          scroll_texts=on \
                          label.scroll_duration=150 \
                          label.padding_left=6 label.padding_right=8 \
                          script="$SCRIPT" \
                          click_script="$NP toggle" \
           --subscribe np.label music_change mouse.entered mouse.exited.global mouse.scrolled \
           \
           --add slider np.progress left 60 \
           --set np.progress drawing=off \
                             padding_left=2 padding_right=4 \
                             slider.highlight_color=$WHITE \
                             slider.background.height=3 \
                             slider.background.corner_radius=2 \
                             slider.background.color=$GREY_2 \
                             slider.knob.drawing=off \
                             update_freq=0 \
                             script="$SCRIPT" \
           --subscribe np.progress mouse.clicked \
           \
           --add item np.prev left --set np.prev "${hidden_ctl[@]}" icon=􀊎 click_script="$NP prev" \
           --add item np.play left --set np.play "${hidden_ctl[@]}" icon=􀊈 click_script="$NP toggle" \
           --add item np.next left --set np.next "${hidden_ctl[@]}" icon=􀊐 click_script="$NP next" \
                                   padding_right=8
