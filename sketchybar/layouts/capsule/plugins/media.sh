#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/nowplaying.sh"

[ "$SENDER" = "mouse.exited.global" ] && { sketchybar --set "$NAME" popup.drawing=off; exit 0; }

if np_read; then
  LABEL="$NP_TITLE"; [ -n "$NP_ARTIST" ] && LABEL="$NP_TITLE · $NP_ARTIST"
  if [ "$NP_STATE" = playing ]; then IC=$WHITE; LC=$GREY_4; else IC=$GREY_2; LC=$GREY_3; fi
  sketchybar --animate tanh 15 --set "$NAME" drawing=on label="$LABEL" icon.color=$IC label.color=$LC
else
  sketchybar --set "$NAME" drawing=off popup.drawing=off
fi
