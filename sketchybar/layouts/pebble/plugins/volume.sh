#!/bin/bash
# Volume icon only. On volume_change SketchyBar passes the level in $INFO;
# on load or wake, read it from macOS so the icon isn't blank until the first change.
if [ "$SENDER" = volume_change ]; then
  VOL="$INFO"
else
  VOL="$(osascript -e 'output volume of (get volume settings)' 2>/dev/null)"
  [ "$(osascript -e 'output muted of (get volume settings)' 2>/dev/null)" = true ] && VOL=0
fi
case $VOL in
  [6-9][0-9]|100) ICON=􀊩 ;; [3-5][0-9]) ICON=􀊥 ;; [1-9]|[1-2][0-9]) ICON=􀊡 ;; *) ICON=􀊣 ;;
esac
sketchybar --set "$NAME" icon="$ICON"
