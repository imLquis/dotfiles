#!/bin/bash
# i3bar classic: i3wm's default bar, at the bottom like i3 itself.
# Bordered workspace buttons on the left (focused = blue), an i3status line
# on the right: "CPU 12% | MEM 54% | VOL 40% | BAT 80% | 2026-12-17 00:04:12".
# Monospace, no icons, no rounding. Default theme: i3 (try: nord, gruvbox).
# AeroSpace's gaps follow automatically (aerospace.gaps).
# Sourced by ../../sketchybarrc.

ITEM_DIR="$LAYOUT_DIR/items"

sketchybar --bar \
  position=bottom \
  height=24 \
  margin=0 \
  y_offset=0 \
  corner_radius=0 \
  color=0xff${BAR_COLOR:4} \
  border_width=0 \
  blur_radius=0 \
  shadow=off \
  sticky=off \
  padding_left=2 \
  padding_right=6

default=(
  padding_left=0
  padding_right=0
  icon.drawing=off
  label.font="Menlo:Regular:11.0"
  label.color=$GREY_4
  label.padding_left=0
  label.padding_right=0
  background.drawing=off
)
sketchybar --default "${default[@]}"

# sep <name>: i3status separator
sep() {
  sketchybar --add item "$1" right \
             --set "$1" label="|" label.color=$GREY_2 label.padding_left=7 label.padding_right=7
}

source $ITEM_DIR/workspaces.sh
source $ITEM_DIR/status.sh

sketchybar --update
