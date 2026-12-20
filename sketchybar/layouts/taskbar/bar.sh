#!/bin/bash
# Taskbar: a Linux-style panel along the top edge. Left: a launcher and the
# active app. Middle: workspaces as big dots, placed just left of the MacBook
# notch (SketchyBar's "q" position) so they never hide behind it; on screens
# without a notch they sit near the centre. Right: a tray with volume, battery
# and a two-part clock. notch_width=250 keeps the dots clear of the notch:
# raise it if they still touch, lower it to move them closer. Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"

sketchybar --bar \
  position=top \
  height=36 \
  margin=0 \
  y_offset=0 \
  corner_radius=0 \
  color=$BAR_COLOR \
  border_width=1 \
  border_color=$BAR_BORDER_COLOR \
  blur_radius=30 \
  shadow=off \
  sticky=off \
  notch_width=250 \
  padding_left=10 \
  padding_right=10

default=(
  padding_left=4
  padding_right=4
  icon.font="SF Pro:Semibold:14.0"
  label.font="SF Pro:Medium:12.0"
  icon.color=$GREY_4
  label.color=$GREY_4
  icon.padding_left=6
  icon.padding_right=4
  label.padding_left=4
  label.padding_right=6
  background.drawing=off
  background.color=$ITEM_BG_COLOR
  background.corner_radius=8
  background.height=30
)
sketchybar --default "${default[@]}"

source $ITEM_DIR/launcher.sh
source $ITEM_DIR/app.sh
source $ITEM_DIR/spaces.sh
source $ITEM_DIR/tray.sh

sketchybar --update
