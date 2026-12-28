#!/bin/bash
# Agenda island: shows the calendar helper's current / next event (see items/agenda.sh)
[ "$SENDER" = "mouse.exited.global" ] && { sketchybar --set agenda popup.drawing=off; exit 0; }
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/calendar.sh"

# Startup and the minute check: build / restart the helper if needed
[ "$SENDER" = calendar_update ] || cal_ensure

# sketchybar --query does not escape these, which would break reading the item's state
plain() { tr '"\\' "'/" <<<"$1"; }

# show <title> <title color> <dot color> [time] [time color]
show() {
  local when=on pad=3
  [ -n "$4" ] || { when=off; pad=10; }
  sketchybar --set agenda label="$1" label.color="$2" icon.color="$3" label.padding_right=$pad \
             --set agenda.when drawing=$when label="$4" label.color="${5:-$GREY_3}"
}

if ! cal_read; then
  show "No events" "$GREY_3" "$GREY_2"
elif [ "$CAL_STATE" = denied ]; then
  show "Calendar access is off" "$GREY_4" "$GREY_3"
elif [ "$CAL_KIND" = now ] || (( CAL_START - $(date +%s) <= 600 )); then
  # Going on, or starting within 10 minutes: brighter
  show "$(plain "$CAL_TITLE")" "$WHITE" "${CAL_COLOR:-$GREY_4}" "$(cal_when)" "$GREY_4"
else
  show "$(plain "$CAL_TITLE")" "$GREY_4" "${CAL_COLOR:-$GREY_4}" "$(cal_when)"
fi
