#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/nowplaying.sh"

EXTRA=(np.progress np.prev np.play np.next)

show_extra() {   # show_extra on|off
  local args=() i
  for i in "${EXTRA[@]}"; do args+=(--set "$i" drawing=$1); done
  if [ "$1" = on ]; then args+=(--set np.progress update_freq=2); else args+=(--set np.progress update_freq=0); fi
  sketchybar --animate tanh 12 "${args[@]}"
}

hide_all() {
  sketchybar --set np.art drawing=off --set np.label drawing=off
  show_extra off
}

case "$SENDER" in
  mouse.entered)      show_extra on; exit 0 ;;
  mouse.exited.global) show_extra off; exit 0 ;;
  mouse.scrolled)     np_ctl vol $(( ${SCROLL_DELTA:-0} > 0 ? 5 : -5 )); exit 0 ;;
  mouse.clicked)      [ "$NAME" = np.progress ] && np_ctl seek "${PERCENTAGE%.*}"; exit 0 ;;
  routine)            np_read && sketchybar --set np.progress slider.percentage=$NP_PCT; exit 0 ;;
esac

# music_change, forced (startup) and manual triggers
if np_read; then
  LABEL="$NP_TITLE"; [ -n "$NP_ARTIST" ] && LABEL="$NP_TITLE · $NP_ARTIST"
  ART="$(np_art)"
  if [ -n "$ART" ]; then art=(drawing=on background.image="$ART" background.image.drawing=on)
  else art=(drawing=off); fi
  [ "$NP_STATE" = playing ] && LC=$GREY_4 || LC=$GREY_3
  sketchybar --animate tanh 15 \
             --set np.art "${art[@]}" \
             --set np.label drawing=on label="$LABEL" label.color=$LC \
             --set np.progress slider.percentage=$NP_PCT
  if [ "$NP_STATE" = paused ]; then
    ( sleep 3; np_read && [ "$NP_STATE" = playing ] || hide_all ) &
  fi
else
  hide_all
fi
