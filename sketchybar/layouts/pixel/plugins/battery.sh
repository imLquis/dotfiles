#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/dots.sh"

BATT_INFO="$(pmset -g batt)"
PERCENTAGE="$(echo "$BATT_INFO" | grep -Eo "\d+%" | cut -d% -f1)"
CHARGING="$(echo "$BATT_INFO" | grep 'AC Power')"

if [ -z "$PERCENTAGE" ]; then
  exit 0
fi

# Dot meter as the icon; low battery is the only time it turns white.
COLOR=$GREY_4
[ "$PERCENTAGE" -le 20 ] && [ -z "$CHARGING" ] && COLOR=$WHITE

LABEL="${PERCENTAGE}%"
[ -n "$CHARGING" ] && LABEL="${PERCENTAGE}% +"

sketchybar --set "$NAME" icon="$(dots "$PERCENTAGE" 5)" icon.color="$COLOR" label="$LABEL"
