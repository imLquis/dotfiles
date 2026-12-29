#!/bin/bash
# Yellow icon: Low Power Mode is on. Left-click: leaf (Low Power Mode) or bolt
# (normal power), the active one on a lighter tile. Right-click: switch straight away.
CLICK="$LAYOUT_DIR/plugins/battery_click.sh"
sketchybar --add item battery right \
           --set battery update_freq=120 \
                         icon.font="SF Pro:Regular:15.0" \
                         icon.padding_left=10 \
                         label.color=$GREY_3 \
                         label.padding_right=10 \
                         script="$LAYOUT_DIR/plugins/battery.sh" \
                         click_script="$CLICK" \
           --subscribe battery system_woke power_source_change

mode=(
  icon.font="SF Pro:Semibold:15.0"
  icon.padding_left=16
  icon.padding_right=16
  icon.color=$GREY_3
  padding_left=5
  padding_right=5
  background.drawing=on
  background.color=$TRANSPARENT
  background.height=32
  background.corner_radius=8
  label.drawing=off
)
# Called by bar.sh once the island exists
battery_popup() {
  sketchybar --add item battery.low popup.status_island \
             --set battery.low "${mode[@]}" icon=􀥲 click_script="$CLICK 1" \
             --add item battery.normal popup.status_island \
             --set battery.normal "${mode[@]}" icon=􀋦 click_script="$CLICK 0"
}
