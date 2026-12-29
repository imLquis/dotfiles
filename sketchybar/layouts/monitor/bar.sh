#!/bin/bash
# Live monitor: scrolling CPU and memory sparklines (SketchyBar's graph
# component) and, in the centre, a line that fills up over the day.
# Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"

sketchybar --bar \
  position=top \
  height=32 \
  margin=8 \
  y_offset=4 \
  corner_radius=0 \
  color=$BAR_COLOR \
  border_width=1 \
  border_color=$BAR_BORDER_COLOR \
  blur_radius=20 \
  shadow=off \
  sticky=off \
  padding_left=8 \
  padding_right=8

default=(
  padding_left=4
  padding_right=4
  icon.font="$FONT:Regular:11.0"
  label.font="$FONT:Regular:11.0"
  icon.color=$GREY_2
  label.color=$GREY_4
  icon.padding_left=4
  icon.padding_right=4
  label.padding_left=4
  label.padding_right=4
  background.drawing=off
)
sketchybar --default "${default[@]}"

# -- Left: workspaces as numbers (reuses the statusline workspace logic)
source $ITEM_DIR/spaces.sh
# -- Centre: day progress
source $ITEM_DIR/day.sh
# -- Right (rightmost first)
source $ITEM_DIR/clock.sh
source $ITEM_DIR/battery.sh
source $ITEM_DIR/graphs.sh

sketchybar --update
