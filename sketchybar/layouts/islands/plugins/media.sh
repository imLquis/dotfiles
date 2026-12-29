#!/bin/bash
# Music island: song, and the play or pause symbol in its pop-up (see items/media.sh)
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/nowplaying.sh"

if np_read; then
  LABEL="$NP_TITLE"; [ -n "$NP_ARTIST" ] && LABEL="$NP_TITLE - $NP_ARTIST"
  if [ "$NP_STATE" = playing ]; then PLAY=􀊆 COLOR=$GREY_4; else PLAY=􀊄 COLOR=$GREY_3; fi
  sketchybar --set media drawing=on label="$LABEL" label.color=$COLOR \
             --set media.play icon=$PLAY
else
  sketchybar --set media drawing=off --set media_island popup.drawing=off
fi
