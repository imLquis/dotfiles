#!/bin/bash
# Pixel / dot-matrix layout, matched to the monochrome Saturn wallpaper.
# Near-black translucent bar, hairline border, DepartureMono pixel font,
# braille dot meters and dotted separators. Default theme: auto.
# Sourced by ../../sketchybarrc with CONFIG_DIR, PLUGIN_DIR and LAYOUT_DIR set.

ITEM_DIR="$LAYOUT_DIR/items"

##### Bar Appearance #####
# https://felixkratz.github.io/SketchyBar/config/bar
sketchybar --bar \
  position=top \
  height=32 \
  margin=8 \
  y_offset=4 \
  corner_radius=0 \
  border_width=1 \
  border_color=$BAR_BORDER_COLOR \
  blur_radius=20 \
  color=$BAR_COLOR \
  shadow=off \
  sticky=off \
  padding_left=10 \
  padding_right=10

##### Defaults #####
# DepartureMono is drawn on an 11px grid, so 11pt keeps the pixels crisp.
default=(
  padding_left=4
  padding_right=4
  icon.font="SF Pro:Regular:12.0"
  label.font="$FONT:Regular:11.0"
  icon.color=$GREY_4
  label.color=$GREY_4
  icon.padding_left=4
  icon.padding_right=4
  label.padding_left=4
  label.padding_right=4
  background.color=$ITEM_BG_COLOR
  background.corner_radius=0
  background.height=20
  background.border_width=0
)
sketchybar --default "${default[@]}"

# Dotted separator, reused on both sides: separator <name> <position>
separator() {
  sketchybar --add item "$1" "$2" \
             --set "$1" icon.drawing=off \
                        label="·  ·  ·" \
                        label.color=$GREY_1 \
                        label.padding_left=6 \
                        label.padding_right=6 \
                        background.drawing=off
}

# -- Left Side Items --
source $ITEM_DIR/spaces.sh
separator sep_left left
source $ITEM_DIR/front_app.sh

# --- Right Side Items (rightmost first) ---
source $ITEM_DIR/calendar.sh
separator sep_right right
source $ITEM_DIR/battery.sh
source $ITEM_DIR/volume.sh
sketchybar --add bracket status battery volume \
           --set status background.color=$TRANSPARENT \
                        background.border_color=$BRACKET_BORDER_COLOR \
                        background.border_width=1 \
                        background.corner_radius=0 \
                        background.height=22
source $ITEM_DIR/media.sh   # right items stack leftwards: media sits left of the status group
# source $ITEM_DIR/cpu.sh
# source $ITEM_DIR/ram.sh
# source $ITEM_DIR/pressure.sh
# source $ITEM_DIR/network.sh

##### Finalizing Setup #####
sketchybar --update
