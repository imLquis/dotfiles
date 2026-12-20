#!/bin/bash
# Polybar "colorblocks" style (after adi1090x/polybar-themes): a flat,
# full-width bar of two-tone blocks. Each module = a coloured icon block
# (palette accent, dark glyph) + a darker block with the value.
# Default theme: gruvbox (also great: everforest, nord).
# Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export DARK_TEXT="0xff${BAR_COLOR:4}"

sketchybar --bar \
  position=top \
  height=30 \
  margin=0 \
  y_offset=0 \
  corner_radius=0 \
  color=0xff${BAR_COLOR:4} \
  border_width=0 \
  blur_radius=0 \
  shadow=off \
  sticky=off \
  padding_left=6 \
  padding_right=6

# block <name> <side> <icon> <accent colour>: two-tone module
block() {
  sketchybar --add item "$1" "$2" \
             --set "$1" icon="$3" \
                        icon.color=$DARK_TEXT \
                        icon.padding_left=9 icon.padding_right=9 \
                        icon.background.drawing=on \
                        icon.background.color=$4 \
                        icon.background.height=22 \
                        icon.background.corner_radius=0 \
                        label.padding_left=9 label.padding_right=9 \
                        label.background.drawing=on \
                        label.background.color=$GREY_1 \
                        label.background.height=22 \
                        label.background.corner_radius=0
}

default=(
  padding_left=3
  padding_right=3
  icon.font="$FONT:Regular:13.0"
  label.font="$FONT:Regular:11.0"
  label.color=$GREY_4
  background.drawing=off
)
sketchybar --default "${default[@]}"

# -- Left --
source $ITEM_DIR/workspaces.sh
source $ITEM_DIR/window.sh
# -- Right (rightmost first) --
source $ITEM_DIR/right.sh

sketchybar --update
