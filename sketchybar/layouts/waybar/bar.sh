#!/bin/bash
# Waybar (Hyprland) style: a floating row of rounded "modules", each its own
# pill on a transparent bar, with Nerd Font icons tinted in the palette's
# accent colours. Active workspace = a wide accent pill, others = numbers.
# Default theme: catppuccin (also great: tokyonight, rosepine, nord).
# Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export MODULE_BG="0xf2${GREY_1:4}"       # surface0, slightly see-through
export DARK_TEXT="0xff${BAR_COLOR:4}"     # base colour, for text on accent pills

sketchybar --bar \
  position=top \
  height=36 \
  margin=10 \
  y_offset=6 \
  color=$TRANSPARENT \
  border_width=0 \
  shadow=off \
  sticky=off \
  padding_left=0 \
  padding_right=0

default=(
  padding_left=4
  padding_right=4
  icon.font="$FONT:Regular:14.0"
  label.font="$FONT:Regular:11.0"
  icon.color=$GREY_4
  label.color=$GREY_4
  icon.padding_left=12
  icon.padding_right=6
  label.padding_left=0
  label.padding_right=12
  background.drawing=on
  background.color=$MODULE_BG
  background.corner_radius=14
  background.height=30
  background.border_width=0
)
sketchybar --default "${default[@]}"

# -- Left --
source $ITEM_DIR/launcher.sh
source $ITEM_DIR/workspaces.sh
source $ITEM_DIR/window.sh
# -- Centre --
source $ITEM_DIR/clock.sh
# -- Right (rightmost first) --
source $ITEM_DIR/power.sh
source $ITEM_DIR/battery.sh
source $ITEM_DIR/volume.sh
source $ITEM_DIR/memory.sh
source $ITEM_DIR/cpu.sh
source $ITEM_DIR/media.sh

sketchybar --update
