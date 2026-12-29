#!/bin/bash
# Click handler for the app island: toggles a list of the front app's windows, each
# with its workspace number. A click on one jumps to it.
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/layouts/islands/plugins/popup.sh"
WM="$CONFIG_DIR/plugins/wm.sh"
CLOSE="sketchybar --set app_island popup.drawing=off"

open_popup() {
  local app id ws focused title color n=0
  app="$(query front_app .label.value)"
  FONT_LABEL="$(query calendar .label.font)" # the bar's font (theme.sh font)
  ROW_WIDTH=320
  args=()
  add_heading app.window.heading app_island "$app" "$WHITE"
  while IFS=$'\t' read -r id ws focused title; do
    [ -n "$id" ] || continue
    color=$GREY_4; [ "$focused" = true ] && color=$WHITE
    # Quotes and backslashes in a title would break sketchybar --query
    title="$(tr '"\\' "'/" <<<"$title")"
    add_row "app.window.$n" app_island "$ws" "$GREY_3" "${title:-$app}" "$color" \
      "$CLOSE; $WM focus-window $(printf %q "$id")"
    n=$((n + 1))
  done < <("$WM" app-windows "$app")
  [ $n -gt 0 ] || add_row app.window.0 app_island "" "$GREY_3" "No windows" "$GREY_3" "$CLOSE"

  sketchybar --remove '/app\.window\..*/' >/dev/null 2>&1
  sketchybar "${args[@]}"
  show_popup app_island
}

if [ "$(query app_island .popup.drawing)" = on ]; then close_popups; else open_popup; fi
