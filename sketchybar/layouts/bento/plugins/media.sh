#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/nowplaying.sh"

case "$SENDER" in
  mouse.exited.global) sketchybar --set np.art popup.drawing=off; exit 0 ;;
  mouse.clicked)       np_ctl seek "${PERCENTAGE%.*}"; exit 0 ;;
  routine)             np_read && sketchybar --set np.progress slider.percentage=$NP_PCT; exit 0 ;;
esac
[ "$NAME" = np.art ] || exit 0   # music_change / startup: handled once, by np.art

if np_read; then
  ART="$(np_art)"
  if [ -n "$ART" ]; then
    art=(background.image="$ART" background.image.drawing=on icon.drawing=off)
    pop=(background.image="$ART" background.image.drawing=on drawing=on)
  else  # no cover: a note glyph in its place
    art=(background.image.drawing=off icon=􀑪 icon.drawing=on icon.color=$GREY_3 icon.padding_left=4)
    pop=(drawing=off)
  fi
  if [ "$NP_STATE" = playing ]; then TC=$GREY_4; FREQ=2; else TC=$GREY_3; FREQ=0; fi
  sketchybar --animate tanh 15 \
             --set np.idle drawing=off \
             --set np.art drawing=on "${art[@]}" \
             --set np.title drawing=on label="$NP_TITLE" label.color=$TC \
             --set np.artist drawing=on label="${NP_ARTIST:-Apple Music}" \
             --set np.progress drawing=on slider.percentage=$NP_PCT update_freq=$FREQ \
             --set npp.art "${pop[@]}" \
             --set npp.album label="$NP_ALBUM"
else
  sketchybar --animate tanh 15 \
             --set np.idle drawing=on \
             --set np.art drawing=off popup.drawing=off \
             --set np.title drawing=off \
             --set np.artist drawing=off \
             --set np.progress drawing=off update_freq=0
fi
