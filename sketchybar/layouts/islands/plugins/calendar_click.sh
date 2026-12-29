#!/bin/bash
# Click handler for the clock. Left-click toggles this month's calendar with today
# highlighted; right-click opens Calendar, as does a click on the month.
# The month is a picture (calendar_image.js), because rows of text can't hold a grid.
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/layouts/islands/plugins/popup.sh"
CACHE="$HOME/.cache/sketchybar"

open_popup() {
  local family date image size
  family="$(query calendar .label.font)"; family="${family%%:*}" # follows theme.sh font
  date="$(date +%Y-%-m-%-d)"
  # Drawn once per day, font and theme: the name holds all that it depends on
  image="$CACHE/month-$(tr -c 'A-Za-z0-9\n' - <<<"$date$family$WHITE$GREY_4$GREY_3$GREY_1").png"
  if [ ! -s "$image" ] || [ ! -s "$image.size" ] ||
     [ "$CONFIG_DIR/layouts/islands/plugins/calendar_image.js" -nt "$image" ]; then
    mkdir -p "$CACHE"
    rm -f "$CACHE"/month-*.png "$CACHE"/month-*.png.size
    osascript -l JavaScript "$CONFIG_DIR/layouts/islands/plugins/calendar_image.js" \
      "$image" "$family" "$date" "$WHITE" "$GREY_4" "$GREY_3" "$GREY_1" > "$image.size"
  fi
  size="$(cat "$image.size")"
  sketchybar --set clock_island popup.height="${size#* }" \
             --set clock.month width="${size% *}" background.image="$image"
  show_popup clock_island
}

if [ "$BUTTON" = right ]; then
  close_popups
  open -a Calendar
elif [ "$(query clock_island .popup.drawing)" = on ]; then
  close_popups
else
  open_popup
fi
