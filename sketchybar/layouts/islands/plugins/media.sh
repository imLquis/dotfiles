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
  # The song's card in the pop-up. The name holds all that it depends on, so it is
  # drawn once per song, theme and font; the cover can come a moment after the song.
  ART="$(np_art 224)"
  # From theme.sh font, as this first runs before the bar has applied it ("layout",
  # or none: draw.js falls back to the system font, which is what the layout uses)
  FAMILY="$(cat "$HOME/.cache/sketchybar_font" 2>/dev/null)"
  KEY="$(md5 -q -s "$NP_TITLE|$NP_ARTIST|$ART|$FAMILY|$WHITE$GREY_4$GREY_3$GREY_2")"
  CARD="$NP_CACHE/song_$KEY.png"
  DRAW="$CONFIG_DIR/layouts/islands/plugins/draw.js"
  if [ ! -s "$CARD" ] || [ "$DRAW" -nt "$CARD" ]; then
    find "$NP_CACHE" -maxdepth 1 -name 'song_*.png' -delete
    osascript -l JavaScript "$DRAW" song "$CARD" "${FAMILY:-layout}" "$NP_TITLE" "$NP_ARTIST" "$ART" \
      "$WHITE" "$GREY_4" "$GREY_3" "$GREY_2" >/dev/null
  fi
  sketchybar --set media.song background.image="$CARD"
else
  sketchybar --set media drawing=off --set media_island popup.drawing=off
fi
