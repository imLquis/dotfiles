#!/bin/bash

# The volume_change event supplies the current volume percentage in $INFO.
source "$CONFIG_DIR/plugins/dots.sh"

if [ "$SENDER" = "volume_change" ]; then
  VOLUME=$INFO
  if [ "$VOLUME" -eq 0 ]; then
    sketchybar --set "$NAME" icon="$(dots 0 5)" label="mute"
  else
    sketchybar --set "$NAME" icon="$(dots "$VOLUME" 5)" label="$VOLUME%"
  fi
fi
