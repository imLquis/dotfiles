#!/bin/bash
[ "$SENDER" = "mouse.exited.global" ] && { sketchybar --set battery popup.drawing=off; exit 0; }
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && exit 0
case $PCT in
  9[0-9]|100) ICON=􀛨 ;; [6-8][0-9]) ICON=􀺸 ;; [3-5][0-9]) ICON=􀺶 ;; [1-2][0-9]) ICON=􀛩 ;; *) ICON=􀛪 ;;
esac
COLOR=$GREY_4 LOW=$GREY_2 NORMAL=$WHITE
echo "$INFO_B" | grep -q 'AC Power' && ICON=􀢋
[ "$PCT" -le 20 ] && ! echo "$INFO_B" | grep -q 'AC Power' && COLOR=$WHITE
# Low Power Mode: yellow, like the macOS menu bar
if [ "$(pmset -g | awk '$1 == "lowpowermode" { print $2 }')" = 1 ]; then
  COLOR=$ACC_YELLOW LOW=$ACC_YELLOW NORMAL=$GREY_2
fi
sketchybar --set battery icon="$ICON" icon.color=$COLOR label="$PCT%" \
           --set battery.low icon.color=$LOW \
           --set battery.normal icon.color=$NORMAL
