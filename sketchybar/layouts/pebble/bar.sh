#!/bin/bash
# Pebble layout: no bar, only small frosted pebbles hanging 6 px below the top
# edge and 16 px in from the sides. Left: workspace dots (the focused one is a
# wider pill that slides), then an Apple Music pebble that only exists while a
# track plays and opens controls on hover. Right: one pebble with the volume
# icon, battery icon, date and time. Each pebble carries its own blur.
# Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export PEBBLE="0x$(glass_alpha 73)${GREY_1:4}"  # theme's darkest tone at 45% (more if the wallpaper needs it), blurred

sketchybar --bar \
  position=top \
  height=30 \
  margin=16 \
  y_offset=6 \
  color=$TRANSPARENT \
  border_width=0 \
  blur_radius=0 \
  shadow=off \
  sticky=off \
  padding_left=0 \
  padding_right=0

default=(
  padding_left=2
  padding_right=2
  icon.font="SF Pro:Semibold:12.0"
  label.font="SF Pro:Medium:12.0"
  icon.color=$GREY_4
  label.color=$GREY_4
  icon.padding_left=3
  icon.padding_right=3
  label.padding_left=3
  label.padding_right=3
  background.drawing=off
)
sketchybar --default "${default[@]}"

# pebble <name> <member items or /regex/...>: a frosted rounded backing
pebble() {
  local name=$1; shift
  sketchybar --add bracket "$name" "$@" \
             --set "$name" background.drawing=on \
                           background.color=$PEBBLE \
                           background.corner_radius=13 \
                           background.height=26 \
                           background.border_width=1 \
                           background.border_color=$BAR_BORDER_COLOR \
                           background.shadow.drawing=on \
                           blur_radius=30
}
# pad <name> <left|right> <width>: invisible spacer
pad() {
  sketchybar --add item "$1" "$2" --set "$1" width="$3" icon.drawing=off label.drawing=off
}

# -- Left --
source $ITEM_DIR/spaces.sh
pebble ws_pebble ws_pad_l '/space\..*/' ws_pad_r
pad gap_l1 left 8
source $ITEM_DIR/media.sh
pebble media_pebble '/np\..*/'

# -- Right --
source $ITEM_DIR/clock.sh
pebble clock_pebble '/clk\..*/'
source $ITEM_DIR/calendar.sh
pebble cal_pebble cal.dot cal.title cal.when

sketchybar --update
