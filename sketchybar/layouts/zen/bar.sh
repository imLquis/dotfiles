#!/bin/bash
# Zen layout: notch-friendly and nearly empty. No background, no boxes.
# Left: focused workspace number + app name. Right: the time, and the battery
# only when it's low or charging. Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"

sketchybar --bar \
  position=top \
  height=32 \
  margin=14 \
  y_offset=2 \
  color=$TRANSPARENT \
  border_width=0 \
  shadow=off \
  sticky=off \
  padding_left=4 \
  padding_right=4

default=(
  padding_left=0
  padding_right=0
  icon.drawing=off
  label.font="$FONT:Regular:11.0"
  label.color=$GREY_3
  label.padding_left=6
  label.padding_right=6
  background.drawing=off
)
sketchybar --default "${default[@]}"

source $ITEM_DIR/workspace.sh
source $ITEM_DIR/front_app.sh
source $ITEM_DIR/clock.sh
source $ITEM_DIR/battery.sh

sketchybar --update
