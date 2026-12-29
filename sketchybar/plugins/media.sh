#!/bin/bash

# Shows "Title - Artist" from Apple Music while a track is playing; hides otherwise.
# On music_change, $INFO is the notification's userInfo as JSON
# (keys like "Name", "Artist", "Player State").

if [ "$SENDER" = "music_change" ] && [ -n "$INFO" ]; then
  STATE="$(echo "$INFO" | jq -r '."Player State" // empty')"
  TITLE="$(echo "$INFO" | jq -r '.Name // empty')"
  ARTIST="$(echo "$INFO" | jq -r '.Artist // empty')"
else
  # Startup / reload: ask Music directly, but never launch it if it isn't running.
  if ! pgrep -xq Music; then
    sketchybar --set "$NAME" drawing=off
    exit 0
  fi
  IFS=$'\t' read -r STATE TITLE ARTIST < <(osascript <<'EOF'
tell application "Music"
  set s to player state as text
  if s is "playing" then
    return "Playing" & tab & (name of current track) & tab & (artist of current track)
  end if
  return s
end tell
EOF
)
fi

if [ "$STATE" = "Playing" ] && [ -n "$TITLE" ]; then
  LABEL="$TITLE"
  [ -n "$ARTIST" ] && LABEL="$TITLE - $ARTIST"
  sketchybar --set "$NAME" label="$LABEL" drawing=on
else
  sketchybar --set "$NAME" drawing=off
fi
