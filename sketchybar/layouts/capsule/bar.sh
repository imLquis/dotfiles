#!/bin/bash
# Capsule layout: one centred glass pill that floats 180 px in from both screen
# edges and 6 px below the top. Workspace dots, the app and the current Apple
# Music track left of the notch; volume, battery and the clock right of it.
# No item backgrounds: spacing alone separates the groups.
# Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export GLASS="0x$(glass_alpha 59)${GREY_1:4}" # theme's darkest tone at 35% (more if the wallpaper needs it), blurred
export GLASS_POPUP="0xcc${GREY_1:4}"          # popups need more contrast

sketchybar --bar \
  position=top \
  height=32 \
  margin=60 \
  y_offset=6 \
  corner_radius=16 \
  blur_radius=30 \
  color=$GLASS \
  border_width=1 \
  border_color=$BAR_BORDER_COLOR \
  shadow=on \
  sticky=off \
  padding_left=12 \
  padding_right=12

default=(
  padding_left=3
  padding_right=3
  icon.font="SF Pro:Semibold:13.0"
  label.font="SF Pro:Medium:12.0"
  icon.color=$GREY_4
  label.color=$GREY_4
  icon.padding_left=3
  icon.padding_right=3
  label.padding_left=3
  label.padding_right=3
  background.drawing=off
  popup.background.color=$GLASS_POPUP
  popup.background.corner_radius=12
  popup.background.border_width=1
  popup.background.border_color=$BAR_BORDER_COLOR
  popup.blur_radius=30
  popup.y_offset=6
)
sketchybar --default "${default[@]}"

# gap <name> <left|right> <width>: empty space between groups
gap() {
  sketchybar --add item "$1" "$2" --set "$1" width="$3" icon.drawing=off label.drawing=off
}

# -- Left: workspaces, app, music --
source $ITEM_DIR/spaces.sh
gap gap_l1 left 14
source $ITEM_DIR/front_app.sh
gap gap_l2 left 14
source $ITEM_DIR/media.sh

# -- Right (rightmost first): clock, battery, volume --
source $ITEM_DIR/status.sh

sketchybar --update
