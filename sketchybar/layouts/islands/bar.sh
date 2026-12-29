#!/bin/bash
# Islands layout: no bar background. Items are grouped into separate floating,
# rounded "islands" (one per workspace · pop-ups · app | music · audio · battery · agenda · clock), FelixKratz-style.
# Island colour is the theme's darkest tone, so it works with every theme.
# Default theme: auto. Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"
export ISLAND_COLOR="0xe6${GREY_1:4}" # theme's GREY_1 at 90% opacity
export ISLAND_BORDER="$BAR_BORDER_COLOR"
export ISLAND_FOCUS="$GREY_2" # fill of the focused workspace's island

sketchybar --bar \
  position=top \
  height=36 \
  margin=24 \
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
  local name=$1
  shift
  sketchybar --add bracket "$name" "$@" \
    --set "$name" background.drawing=on \
    background.color=$ISLAND_COLOR \
    background.corner_radius=10 \
    background.height=28 \
    background.border_width=1 \
    background.border_color=$ISLAND_BORDER
}
# Pop-up style shared by all islands that have one. The islands (brackets) own the
# pop-ups, not the items in them, so each opens centred under its whole island.
ISLAND_POPUP=(
  popup.align=center
  popup.y_offset=2
  popup.height=34
  popup.blur_radius=30
  popup.background.drawing=on
  popup.background.color=$ISLAND_COLOR
  popup.background.corner_radius=12
  popup.background.border_width=1
  popup.background.border_color=$ISLAND_BORDER
)
# popup_on <island> [popup settings...]: give an island a pop-up
popup_on() {
  local name=$1
  shift
  sketchybar --set "$name" "${ISLAND_POPUP[@]}" "$@"
}
# gap <name> <left|right>: empty space between islands
gap() {
  sketchybar --add item "$1" "$2" \
    --set "$1" width=10 icon.drawing=off label.drawing=off
}

# -- Left --
source $ITEM_DIR/spaces.sh
source $ITEM_DIR/popups.sh
gap gap_l1 left
source $ITEM_DIR/front_app.sh
island app_island front_app
popup_on app_island

# -- Right (rightmost first) --
source $ITEM_DIR/calendar.sh
island clock_island calendar
# Lined up with the right edge: centred, the month would not fit on the screen
popup_on clock_island popup.align=right
calendar_popup
gap gap_r1 right
source $ITEM_DIR/agenda.sh
island agenda_island agenda agenda.when
popup_on agenda_island
gap gap_r2 right
source $ITEM_DIR/battery.sh
island status_island battery
popup_on status_island popup.horizontal=on popup.height=44
battery_popup
gap gap_r3 right
source $ITEM_DIR/volume.sh
source $ITEM_DIR/mic.sh
island audio_island volume mic
popup_on audio_island
volume_popup
# An island has one pop-up, so the mic's sits on an invisible twin of this one
sketchybar --add bracket mic_island volume mic --set mic_island background.drawing=off
popup_on mic_island
gap gap_r4 right
source $ITEM_DIR/media.sh
island media_island media
popup_on media_island popup.horizontal=on popup.height=80
media_popup

# Switching app or workspace closes an open pop-up (plugins/popup.sh covers the rest)
sketchybar --add item popup_close right \
           --set popup_close drawing=off updates=on script="$LAYOUT_DIR/plugins/popup.sh" \
           --subscribe popup_close front_app_switched aerospace_workspace_change space_change

sketchybar --update
