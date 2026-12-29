#!/bin/bash
# Pop-up helpers for the islands. Source it, or run it:
#   popup.sh toggle <island> open or close a pop-up that needs no other work
#   popup.sh                 close them all (script of the popup_close item)
POPUPS="app_island clock_island audio_island mic_island agenda_island status_island media_island"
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

# Rows of a pop-up, all $ROW_WIDTH wide, collected in args. Set FONT_LABEL (font) first.
# add_row <item> <island> <icon> <icon color> <text> <text color> <click script>
# add_heading <item> <island> <text> [color]
add_row() {
  args+=(--add item "$1" "popup.$2"
         --set "$1" padding_left=0 padding_right=0
               icon="$3" icon.color="$4" icon.font="SF Pro:Semibold:12.0"
               icon.width=36 icon.align=center icon.padding_left=6 icon.padding_right=0
               label="$5" label.color="$6" label.font="$FONT_LABEL"
               label.width=$((ROW_WIDTH - 36)) label.padding_left=2 label.padding_right=14
               label.max_chars=$(( (ROW_WIDTH - 52) / 8 ))
               click_script="$7")
}
add_heading() {
  args+=(--add item "$1" "popup.$2"
         --set "$1" padding_left=0 padding_right=0 icon.drawing=off
               label="$3" label.color="${4:-$GREY_3}" label.font="$FONT_LABEL"
               label.width=$ROW_WIDTH label.padding_left=14 label.padding_right=14)
}

toggle_popup() {
  if [ "$(query "$1" .popup.drawing)" = on ]; then close_popups; else show_popup "$1"; fi
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  if [ "$1" = toggle ]; then toggle_popup "$2"; else close_popups; fi
fi
