#!/bin/bash
# Bento layout: one wide frosted tray, 14 px off the sides and 4 px below the
# top, holding small rounded chips like a bento box. Left: a chip per busy
# workspace with its app icons, then an Apple Music chip (cover, title over
# artist, progress line; click for a popup with a bigger cover and controls).
# Right: cpu, memory, volume, battery, clock chips.
# Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export GLASS="0x$(glass_alpha 4d)${GREY_1:4}"   # theme's darkest tone at 30% (more if the wallpaper needs it), blurred
export GLASS_POPUP="0xcc${GREY_1:4}"
export CHIP="$ITEM_BG_COLOR"            # inset chips
export CHIP_FOCUS="0x40${GREY_4:4}"     # focused workspace chip

sketchybar --bar \
  position=top \
  height=36 \
  margin=14 \
  y_offset=4 \
  corner_radius=14 \
  blur_radius=30 \
  color=$GLASS \
  border_width=1 \
  border_color=$BAR_BORDER_COLOR \
  shadow=on \
  sticky=off \
  padding_left=5 \
  padding_right=5

default=(
  padding_left=3
  padding_right=3
  icon.font="SF Pro:Semibold:13.0"
  label.font="SF Pro:Medium:12.0"
  icon.color=$GREY_4
  label.color=$GREY_4
  icon.padding_left=8
  icon.padding_right=3
  label.padding_left=3
  label.padding_right=8
  background.drawing=off
  background.color=$CHIP
  background.corner_radius=9
  background.height=28
  popup.background.color=$GLASS_POPUP
  popup.background.corner_radius=12
  popup.background.border_width=1
  popup.background.border_color=$BAR_BORDER_COLOR
  popup.blur_radius=30
  popup.y_offset=6
)
sketchybar --default "${default[@]}"

# chip <name> <member items or /regex/...>: a rounded chip around several items
chip() {
  local name=$1; shift
  sketchybar --add bracket "$name" "$@" \
             --set "$name" background.drawing=on \
                           background.color=$CHIP \
                           background.corner_radius=9 \
                           background.height=28
}

# -- Left --
source $ITEM_DIR/spaces.sh
source $ITEM_DIR/media.sh
chip media_chip '/np\..*/'

# -- Right --
source $ITEM_DIR/status.sh

sketchybar --update
