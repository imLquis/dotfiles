#!/bin/bash
# Pop-up helpers for the islands. Source it, or run it:
#   popup.sh toggle <island> open or close a pop-up that needs no other work
#   popup.sh                 close them all (script of the popup_close item)
POPUPS="clock_island audio_island mic_island agenda_island status_island media_island"
WATCH="$HOME/.config/sketchybar/layouts/islands/plugins/popup_watch.js"

# query <item> <jq filter>: a value from sketchybar --query. Asks again when the
# answer is empty, which happens now and then while the bar is busy.
query() {
  local out _
  for _ in 1 2 3 4 5; do
    out="$(sketchybar --query "$1" 2>/dev/null | jq -r "$2" 2>/dev/null)"
    [ -n "$out" ] && break
    sleep 0.05
  done
  echo "$out"
}

close_popups() {
  local item args=()
  for item in $POPUPS; do args+=(--set "$item" popup.drawing=off); done
  sketchybar "${args[@]}"
}

# show_popup <island>: open it, close the others, and close it again on a click
# outside the bar or when another window comes to the front. SketchyBar has no event
# for that within one app, so popup_watch.js watches while the pop-up is open.
show_popup() {
  local item state args=()
  for item in $POPUPS; do
    state=off; [ "$item" = "$1" ] && state=on
    args+=(--set "$item" popup.drawing=$state)
  done
  sketchybar "${args[@]}" # in one go, so nothing flickers
  pkill -f "$WATCH"
  ( [ "$(osascript -l JavaScript "$WATCH")" = close ] && close_popups ) >/dev/null 2>&1 &
}

toggle_popup() {
  if [ "$(query "$1" .popup.drawing)" = on ]; then close_popups; else show_popup "$1"; fi
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  if [ "$1" = toggle ]; then toggle_popup "$2"; else close_popups; fi
fi
