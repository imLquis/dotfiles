#!/bin/bash
# Sidebar: a thin vertical bar, built for SketchyBar's left/right mode.
# Icons and short numbers only, one per row (text can't be rotated):
#   top     launcher, then the apps open in the current workspace (the focused
#           app bright, others dim; click one to focus it)
#   centre  workspace pager: ● focused, ◉ has windows, ○ empty (click to go)
#   bottom  music (while playing), volume (icon / %), battery (icon / %),
#           clock (HH / MM)
# Every row has its own background; grouped outlines (brackets) don't work
# vertically. Left by default, `sbp right` moves it. Default theme: auto.
# Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export DARK_TEXT="0xff${BAR_COLOR:4}"

sketchybar --bar \
  position=left \
  height=44 \
  margin=8 \
  y_offset=8 \
  corner_radius=12 \
  color=$BAR_COLOR \
  border_width=1 \
  border_color=$BAR_BORDER_COLOR \
  blur_radius=20 \
  shadow=off \
  sticky=off \
  padding_left=10 \
  padding_right=10

# In vertical mode padding_left/right are the space above/below a row. Row
# heights come from the text; spacing is done with paddings only (drawing
# backgrounds on every row made SketchyBar unstable in this mode).
default=(
  padding_left=4
  padding_right=4
  icon.font="$FONT:Regular:15.0"
  label.font="$FONT:Regular:11.0"
  icon.color=$GREY_4
  label.color=$GREY_3
  icon.padding_left=0
  icon.padding_right=0
  label.padding_left=0
  label.padding_right=0
  background.drawing=off
  background.corner_radius=8
)
sketchybar --default "${default[@]}"

# gap <name> <side> <height>: empty row
# gap <name> <side> <points>: empty row that adds vertical space
gap() { sketchybar --add item "$1" "$2" --set "$1" icon.drawing=off label.drawing=off padding_left=$3 padding_right=0; }

source $ITEM_DIR/top.sh
source $ITEM_DIR/centre.sh
source $ITEM_DIR/bottom.sh

sketchybar --update
