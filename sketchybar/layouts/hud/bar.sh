#!/bin/bash
# HUD / cyberdeck: an uppercase sci-fi readout. Every value sits in a thin
# frame with a dim caption, numbers are fixed-width and zero-padded, and the
# clock ticks in seconds. Default theme: amber (also try: sbt phosphor).
# Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"

sketchybar --bar \
  position=top \
  height=30 \
  margin=0 \
  y_offset=0 \
  corner_radius=0 \
  color=$BAR_COLOR \
  border_width=1 \
  border_color=$BAR_BORDER_COLOR \
  blur_radius=0 \
  shadow=off \
  sticky=off \
  padding_left=8 \
  padding_right=8

# Frames: transparent box with a 1 px border; caption = icon, value = label
default=(
  padding_left=3
  padding_right=3
  icon.font="$FONT:Regular:11.0"
  label.font="$FONT:Regular:11.0"
  icon.color=$GREY_2
  label.color=$GREY_4
  icon.padding_left=7
  icon.padding_right=5
  label.padding_left=0
  label.padding_right=7
  background.drawing=on
  background.color=$TRANSPARENT
  background.border_width=1
  background.border_color=$GREY_1
  background.corner_radius=0
  background.height=20
)
sketchybar --default "${default[@]}"

# deco <name> <side> <text>: unframed decoration
deco() {
  sketchybar --add item "$1" "$2" \
             --set "$1" icon.drawing=off background.drawing=off label="$3" \
                        label.color=$GREY_1 label.padding_left=6 label.padding_right=6
}

# -- Left --
deco hud_tag left "◢◤ DECK"
source $ITEM_DIR/ws.sh
source $ITEM_DIR/app.sh
deco hud_stripe left "/////"

# -- Right (rightmost first) --
source $ITEM_DIR/clock.sh
source $ITEM_DIR/bat.sh
source $ITEM_DIR/sys.sh

sketchybar --update
