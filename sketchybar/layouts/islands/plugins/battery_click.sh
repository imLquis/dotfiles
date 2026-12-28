#!/bin/bash
# battery_click.sh [1|0]: turn Low Power Mode on or off. Without an argument it
# handles a click on the battery: left toggles the pop-up, right switches the mode.
# Only the power source in use changes (macOS keeps one setting for the battery and
# one for the charger). pmset needs admin rights: macOS asks for the password,
# unless the sudoers rule from the README allows these commands.
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/layouts/islands/plugins/popup.sh"
MODE=$1

if [ -z "$MODE" ] && [ "$BUTTON" != right ]; then
  "$CONFIG_DIR/layouts/islands/plugins/battery.sh" # it may have changed in System Settings
  toggle_popup battery
  exit 0
fi

NOW="$(pmset -g | awk '$1 == "lowpowermode" { print $2 }')"
[ -n "$MODE" ] || MODE=$(( ! ${NOW:-0} ))
sketchybar --set battery popup.drawing=off
if [ "$MODE" != "$NOW" ]; then
  if pmset -g batt | grep -q 'AC Power'; then SOURCE=-c; else SOURCE=-b; fi
  sudo -n /usr/bin/pmset $SOURCE lowpowermode "$MODE" 2>/dev/null ||
    osascript -e "do shell script \"/usr/bin/pmset $SOURCE lowpowermode $MODE\" with prompt \"SketchyBar wants to switch Low Power Mode.\" with administrator privileges" >/dev/null 2>&1
fi
"$CONFIG_DIR/layouts/islands/plugins/battery.sh"
