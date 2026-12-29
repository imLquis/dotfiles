#!/bin/bash
# Statusline layout: a tmux / vim-style text bar in the pixel font.
# Left:  1 2 [3]  │  app        Right:  ♪ track  cpu 12% │ mem 54% │ vol 40% │ bat 80% │ Wed 16 Dec 23:56
# Flat, full width, no icons. Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export INVERT_TEXT="0xff${BAR_COLOR:4}"   # bar colour, opaque: text on the inverted (active) segment

sketchybar --bar \
  position=top \
  height=28 \
  margin=0 \
  y_offset=0 \
  corner_radius=0 \
  color=$BAR_COLOR \
  border_width=0 \
  blur_radius=20 \
  shadow=off \
  sticky=off \
  padding_left=8 \
  padding_right=8

default=(
  padding_left=0
  padding_right=0
  icon.font="$FONT:Regular:11.0"
  label.font="$FONT:Regular:11.0"
  icon.color=$GREY_3
  label.color=$GREY_4
  icon.padding_left=0
  icon.padding_right=6
  label.padding_left=0
  label.padding_right=0
  background.drawing=off
)
sketchybar --default "${default[@]}"

# sep <name> <side>: thin vertical divider between segments
sep() {
  sketchybar --add item "$1" "$2" \
             --set "$1" icon.drawing=off label="│" label.color=$GREY_1 \
                        label.padding_left=10 label.padding_right=10
}

# -- Left --
source $ITEM_DIR/spaces.sh
sep sep_l left
source $ITEM_DIR/front_app.sh

# -- Right (rightmost first) --
source $ITEM_DIR/clock.sh
sep sep_r1 right
source $ITEM_DIR/battery.sh
sep sep_r2 right
source $ITEM_DIR/volume.sh
sep sep_r3 right
source $ITEM_DIR/ram.sh
sep sep_r4 right
source $ITEM_DIR/cpu.sh
source $ITEM_DIR/media.sh

sketchybar --update
