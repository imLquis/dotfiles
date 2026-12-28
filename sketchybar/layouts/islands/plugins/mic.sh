#!/bin/bash
# Mic icon: slashed and red when muted, dimmed when the input has no volume control
[ "$SENDER" = "mouse.exited.global" ] && { sketchybar --set mic popup.drawing=off; exit 0; }
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

case "$(osascript -e 'input volume of (get volume settings)')" in
  0)      ICON=􀊳 COLOR=$ACC_RED ;;
  [1-9]*) ICON=􀊱 COLOR=$GREY_4 ;;
  *)      ICON=􀊱 COLOR=$GREY_2 ;;
esac
sketchybar --set mic icon="$ICON" icon.color="$COLOR"
