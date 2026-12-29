#!/bin/bash
# Left-click: slider and output devices. Right-click: mute.
sketchybar --add item volume right \
           --set volume icon.font="SF Pro:Regular:14.0" \
                        label.color=$GREY_3 \
                        label.padding_right=10 \
                        script="$LAYOUT_DIR/plugins/volume.sh" \
                        click_script="$LAYOUT_DIR/plugins/audio_click.sh volume" \
           --subscribe volume volume_change

# Called by bar.sh once the island exists
volume_popup() {
  sketchybar --add slider volume.slider popup.audio_island 180 \
             --set volume.slider icon.drawing=off label.drawing=off \
                          padding_left=12 padding_right=12 \
                          slider.highlight_color=$GREY_4 \
                          slider.background.color=$GREY_2 \
                          slider.background.height=5 \
                          slider.background.corner_radius=3 \
                          slider.knob=􀀁 \
                          slider.knob.font="SF Pro:Regular:12.0" \
                          slider.knob.color=$WHITE \
                          script="$LAYOUT_DIR/plugins/volume.sh" \
             --subscribe volume.slider mouse.clicked
}
