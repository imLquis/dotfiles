#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
INFO_B="$(pmset -g batt)"
PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$PCT" ] && exit 0
case $PCT in
  9[0-9]|100) ICON=􀛨 ;; [6-8][0-9]) ICON=􀺸 ;; [3-5][0-9]) ICON=􀺶 ;; [1-2][0-9]) ICON=􀛩 ;; *) ICON=􀛪 ;;
esac
COLOR=$GREY_4 LOW=$GREY_3 NORMAL=$WHITE LOW_BG=$TRANSPARENT NORMAL_BG=$GREY_2
echo "$INFO_B" | grep -q 'AC Power' && ICON=􀢋
[ "$PCT" -le 20 ] && ! echo "$INFO_B" | grep -q 'AC Power' && COLOR=$WHITE
# Low Power Mode: yellow, like the macOS menu bar
if [ "$(pmset -g | awk '$1 == "lowpowermode" { print $2 }')" = 1 ]; then
  COLOR=$ACC_YELLOW LOW=$ACC_YELLOW NORMAL=$GREY_3 LOW_BG=$GREY_2 NORMAL_BG=$TRANSPARENT
fi
sketchybar --set battery icon="$ICON" icon.color=$COLOR label="$PCT%" \
           --set battery.low icon.color=$LOW background.color=$LOW_BG \
           --set battery.normal icon.color=$NORMAL background.color=$NORMAL_BG
