#!/bin/bash
# "right" items stack upwards from the bottom edge: the first one added is lowest.
# Reading top to bottom: music (while playing), volume icon, volume %,
# battery icon, battery %, HH, MM.
sketchybar --add item sb_min right \
           --set sb_min icon.drawing=off label.color=$WHITE label.font="$FONT:Regular:13.0" \
                        padding_left=0 \
           --add item sb_hour right \
           --set sb_hour icon.drawing=off label.color=$WHITE label.font="$FONT:Regular:13.0" \
                         padding_right=0 update_freq=15 \
                         script="$LAYOUT_DIR/plugins/clock.sh" \
           --subscribe sb_hour system_woke
gap sb_gap_b1 right 10
sketchybar --add item sb_bat_pct right --set sb_bat_pct icon.drawing=off padding_left=0 \
           --add item sb_bat right \
           --set sb_bat label.drawing=off padding_right=0 update_freq=120 \
                        script="$LAYOUT_DIR/plugins/battery.sh" \
           --subscribe sb_bat system_woke power_source_change
gap sb_gap_b2 right 8
sketchybar --add item sb_vol_pct right --set sb_vol_pct icon.drawing=off padding_left=0 \
           --add item sb_vol right \
           --set sb_vol label.drawing=off padding_right=0 \
                        script="$LAYOUT_DIR/plugins/volume.sh" \
           --subscribe sb_vol volume_change
gap sb_gap_b3 right 8
sketchybar --add event music_change com.apple.Music.playerInfo
sketchybar --add item sb_music right \
           --set sb_music drawing=off icon="󰝚" icon.color=$ACC_MAGENTA label.drawing=off \
                          \
                          script="$LAYOUT_DIR/plugins/music.sh" \
                          click_script="osascript -e 'tell application \"Music\" to playpause'" \
           --subscribe sb_music music_change
