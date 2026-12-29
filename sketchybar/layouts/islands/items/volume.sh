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
  sketchybar --add slider volume.slider popup.audio_island 166 \
             --set volume.slider padding_left=0 padding_right=0 \
                          icon.width=36 icon.align=center \
                          icon.padding_left=6 icon.padding_right=0 \
                          label.width=58 label.align=right \
                          label.padding_right=14 \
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
