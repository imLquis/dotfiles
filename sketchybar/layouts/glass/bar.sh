#!/bin/bash
# Liquid-glass layout: tall transparent bar, translucent rounded pills,
# SF Pro, SF Symbol icons. Default theme: gray.
# Sourced by ../../sketchybarrc with CONFIG_DIR, PLUGIN_DIR and LAYOUT_DIR set.

ITEM_DIR="$LAYOUT_DIR/items"

##### Bar Appearance #####
# Configuring the general appearance of the bar.
# These are only some of the options available. For all options see:
# https://felixkratz.github.io/SketchyBar/config/bar
# If you are looking for other colors, see the color picker:
# https://felixkratz.github.io/SketchyBar/config/tricks#color-picker

sketchybar --bar \
  position=top \
  height=40 \
  blur_radius=4 \
  color=$BAR_COLOR \
  sticky=off \
  padding_left=10 \
  padding_right=10

##### Changing Defaults #####
# We now change some default values, which are applied to all further items.
# For a full list of all available item properties see:
# https://felixkratz.github.io/SketchyBar/config/items

default=(
  padding_left=5
  padding_right=5
  icon.font="SF Pro:Semibold:13.0"
  label.font="SF Pro:Semibold:13.0"
  icon.color=$WHITE
  label.color=$WHITE
  icon.padding_left=4
  icon.padding_right=4
  label.padding_left=4
  label.padding_right=4
  background.color=$ITEM_BG_COLOR
  background.corner_radius=5
  background.height=24
)
sketchybar --default "${default[@]}"

# -- Left Side Items --
source $ITEM_DIR/spaces.sh
source $ITEM_DIR/front_app.sh

# --- Right Side Items ---
source $ITEM_DIR/calendar.sh
source $ITEM_DIR/volume.sh
source $ITEM_DIR/battery.sh
source $ITEM_DIR/media.sh   # right items stack leftwards: media sits left of battery
# source $ITEM_DIR/cpu.sh
# source $ITEM_DIR/ram.sh
# source $ITEM_DIR/pressure.sh
# source $ITEM_DIR/network.sh

##### Finalizing Setup #####
# The below command is only needed at the end of the initial configuration to
# force all scripts to run the first time, it should never be run in an item script.

sketchybar --update
