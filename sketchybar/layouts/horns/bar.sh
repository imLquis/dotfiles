#!/bin/bash
# Notch horns: everything hugs the MacBook notch in two black pills, like an
# extension of the camera cutout; the screen corners stay empty.
# Uses SketchyBar's notch positions: q = left of the notch, e = right of it.
# On screens without a notch the horns sit either side of the centre.
# Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export HORN_COLOR=0xff000000   # pure black, same as the notch

sketchybar --bar \
  position=top \
  height=32 \
  margin=0 \
  y_offset=0 \
  color=$TRANSPARENT \
  border_width=0 \
  shadow=off \
  sticky=off \
  notch_width=200

default=(
  padding_left=0
  padding_right=0
  icon.font="$FONT:Regular:11.0"
  label.font="$FONT:Regular:11.0"
  icon.color=$GREY_3
  label.color=$GREY_4
  icon.padding_left=4
  icon.padding_right=4
  label.padding_left=4
  label.padding_right=4
  background.drawing=off
)
sketchybar --default "${default[@]}"

# horn <name> <members...>: black pill whose top runs past the screen edge,
# so only the bottom corners show rounded. If the pills look shifted on your
# screen, tweak HORN_Y (positive moves the pill up).
HORN_Y=10
horn() {
  local name=$1; shift
  sketchybar --add bracket "$name" "$@" \
             --set "$name" background.drawing=on \
                           background.color=$HORN_COLOR \
                           background.corner_radius=12 \
                           background.height=48 \
                           background.y_offset=$HORN_Y
}

# Left horn (q): items stack outwards from the notch
source $ITEM_DIR/left.sh
horn horn_left '/h_l\..*/'
# Right horn (e)
source $ITEM_DIR/right.sh
horn horn_right '/h_r\..*/'

sketchybar --update
