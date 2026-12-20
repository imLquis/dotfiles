#!/bin/bash
# Apple Music chip: 24 pt cover, title over artist, a thin progress line under
# them. Click: popup with a 64 pt cover, the album and controls. When nothing
# plays the chip shrinks to a dim note so the tray doesn't jump around.
# Stacking trick: an item with width=0 lets the next one draw at the same x.
sketchybar --add event music_change com.apple.Music.playerInfo

NP="$PLUGIN_DIR/nowplaying.sh"
SCRIPT="$LAYOUT_DIR/plugins/media.sh"
POP="sketchybar --set np.art popup.drawing=toggle"
TEXT_W=150

sketchybar --add item np.idle left \
           --set np.idle icon=􀑪 icon.color=$GREY_2 icon.padding_left=9 icon.padding_right=9 \
                         label.drawing=off \
                         padding_left=8 \
           \
           --add item np.art left \
           --set np.art drawing=off \
                        width=24 \
                        padding_left=10 padding_right=4 \
                        icon.drawing=off label.drawing=off \
                        background.drawing=on \
                        background.color=$TRANSPARENT \
                        background.image.scale=0.375 \
                        background.image.corner_radius=5 \
                        popup.align=left \
                        popup.horizontal=on \
                        script="$SCRIPT" \
                        click_script="$POP" \
           --subscribe np.art music_change mouse.exited.global \
           \
           --add item np.title left \
           --set np.title drawing=off width=0 \
                          icon.drawing=off \
                          label.font="SF Pro:Semibold:11.0" \
                          label.width=$TEXT_W \
                          label.max_chars=24 \
                          scroll_texts=on \
                          label.scroll_duration=150 \
                          label.y_offset=6 \
                          label.padding_left=4 label.padding_right=0 \
                          click_script="$POP" \
           \
           --add slider np.progress left $(( TEXT_W - 8 )) \
           --set np.progress drawing=off width=0 \
                             y_offset=-11 \
                             padding_left=8 \
                             slider.highlight_color=$WHITE \
                             slider.background.height=2 \
                             slider.background.corner_radius=1 \
                             slider.background.color=$GREY_2 \
                             slider.knob.drawing=off \
                             update_freq=0 \
                             script="$SCRIPT" \
           --subscribe np.progress mouse.clicked \
           \
           --add item np.artist left \
           --set np.artist drawing=off \
                           icon.drawing=off \
                           label.font="SF Pro:Medium:10.0" \
                           label.color=$GREY_3 \
                           label.width=$TEXT_W \
                           label.max_chars=26 \
                           label.y_offset=-4 \
                           label.padding_left=4 label.padding_right=10 \
                           click_script="$POP"

# Popup row: big cover, album, controls
ctl=(icon.font="SF Pro:Semibold:15.0" icon.padding_left=8 icon.padding_right=8 label.drawing=off)
sketchybar --add item npp.art popup.np.art \
           --set npp.art width=64 icon.drawing=off label.drawing=off \
                            padding_left=10 padding_right=6 \
                            background.drawing=on background.color=$TRANSPARENT background.height=64 \
                            background.image.scale=1.0 background.image.corner_radius=8 \
           --add item npp.album popup.np.art \
           --set npp.album icon.drawing=off label.color=$GREY_3 label.max_chars=24 \
           --add item npp.prev popup.np.art --set npp.prev "${ctl[@]}" icon=􀊎 click_script="$NP prev" \
           --add item npp.play popup.np.art --set npp.play "${ctl[@]}" icon=􀊈 click_script="$NP toggle" \
           --add item npp.next popup.np.art --set npp.next "${ctl[@]}" icon=􀊐 click_script="$NP next" padding_right=10
