#!/bin/bash
# Islands layout: no bar background. Items are grouped into separate floating,
# rounded "islands" (workspaces · app | music · status · clock), FelixKratz-style.
# Island colour is the theme's darkest tone, so it works with every theme.
# Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export ISLAND_COLOR="0xe6${GREY_1:4}"     # theme's GREY_1 at 90% opacity
export ISLAND_BORDER="$BAR_BORDER_COLOR"
export ISLAND_FOCUS="$GREY_2"             # pill behind the focused workspace

sketchybar --bar \
  position=top \
  height=36 \
  margin=6 \
  y_offset=4 \
  color=$TRANSPARENT \
  border_width=0 \
  shadow=off \
  sticky=off \
  padding_left=2 \
  padding_right=2

default=(
  padding_left=2
  padding_right=2
  icon.font="SF Pro:Semibold:13.0"
  label.font="SF Pro:Semibold:12.0"
  icon.color=$GREY_4
  label.color=$GREY_4
  icon.padding_left=6
  icon.padding_right=3
  label.padding_left=3
  label.padding_right=6
  background.drawing=off
)
sketchybar --default "${default[@]}"

# island <name> <member items or /regex/...>
island() {
  local name=$1; shift
  sketchybar --add bracket "$name" "$@" \
             --set "$name" background.drawing=on \
                           background.color=$ISLAND_COLOR \
                           background.corner_radius=10 \
                           background.height=28 \
                           background.border_width=1 \
                           background.border_color=$ISLAND_BORDER
}
# gap <name> <left|right>: empty space between islands
gap() {
  sketchybar --add item "$1" "$2" \
             --set "$1" width=10 icon.drawing=off label.drawing=off
}

# -- Left --
source $ITEM_DIR/spaces.sh
island ws_island '/space\..*/' space_pad_l space_pad_r
gap gap_l1 left
source $ITEM_DIR/front_app.sh
island app_island front_app

# -- Right (rightmost first) --
source $ITEM_DIR/calendar.sh
island clock_island calendar
gap gap_r1 right
source $ITEM_DIR/battery.sh
source $ITEM_DIR/volume.sh
island status_island battery volume
gap gap_r2 right
source $ITEM_DIR/media.sh
island media_island media

sketchybar --update
