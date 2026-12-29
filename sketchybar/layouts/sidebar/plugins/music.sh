#!/bin/bash
# Icon only while Apple Music is playing
if [ "$SENDER" = "music_change" ]; then
  STATE="$(echo "$INFO" | jq -r '."Player State" // empty' 2>/dev/null)"
elif pgrep -xq Music; then
  STATE="$(osascript -e 'tell application "Music" to player state as text' 2>/dev/null)"
fi
case "$STATE" in Playing|playing) sketchybar --set "$NAME" drawing=on ;; *) sketchybar --set "$NAME" drawing=off ;; esac
