#!/bin/bash
# Calendar pebble: shows the helper's current / next event (see items/calendar.sh).
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/calendar.sh"

ITEMS=(cal.gap cal.dot cal.title cal.when)

if [ "$1" = click ]; then cal_open; exit 0; fi

# Startup and the 2-minute check: build / restart the helper if needed. Its
# calendar_update trigger then fills the pebble.
[ "$SENDER" = calendar_update ] || cal_ensure

show() {  # show on|off
  local args=() i
  for i in "${ITEMS[@]}"; do args+=(--set "$i" drawing=$1); done
  sketchybar --animate tanh 15 "${args[@]}"
}

cal_read || { show off; exit 0; }

if [ "$CAL_STATE" = denied ]; then
  sketchybar --set cal.dot icon.color=$GREY_3 \
             --set cal.title label="Calendar access is off" label.color=$GREY_4 \
             --set cal.when label="allow" label.color=$GREY_3
  show on
  exit 0
fi

DOT=${CAL_COLOR:-$GREY_4}
WHEN="$(cal_when)"
now=$(date +%s)
# Going on, or starting within 10 minutes: brighter title, accent time
if [ "$CAL_KIND" = now ] || (( CAL_START - now <= 600 )); then
  TC=$WHITE WC=${ACCENT_COLOR:-$WHITE}
else
  TC=$GREY_4 WC=$GREY_3
fi

sketchybar --set cal.dot icon.color=$DOT \
           --set cal.title label="$CAL_TITLE" label.color=$TC \
           --set cal.when label="$WHEN" label.color=$WC
show on
