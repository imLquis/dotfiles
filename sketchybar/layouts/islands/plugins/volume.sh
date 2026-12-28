#!/bin/bash
# Runs for the volume item and for the slider in its pop-up
case "$SENDER" in
  mouse.exited.global) sketchybar --set volume popup.drawing=off; exit 0 ;;
  mouse.clicked)
    osascript -e "set volume output volume $PERCENTAGE" -e 'set volume output muted false'
    exit 0 ;;
  volume_change) ;;
  *) exit 0 ;;
esac

case $INFO in
  [6-9][0-9]|100) ICON=􀊩 ;; [3-5][0-9]) ICON=􀊥 ;; [1-9]|[1-2][0-9]) ICON=􀊡 ;; *) ICON=􀊣 ;;
esac
[ "$(osascript -e 'output muted of (get volume settings)')" = true ] && ICON=􀊣
sketchybar --set volume icon="$ICON" label="$INFO%" \
           --set volume.slider slider.percentage="$INFO"
