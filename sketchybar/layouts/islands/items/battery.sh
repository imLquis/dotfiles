#!/bin/bash
# Yellow icon: Low Power Mode is on. Left-click: leaf (Low Power Mode) or bolt
# (normal power), the active one lit. Right-click: switch straight away.
CLICK="$LAYOUT_DIR/plugins/battery_click.sh"
sketchybar --add item battery right \
           --set battery update_freq=120 \
                         icon.font="SF Pro:Regular:15.0" \
                         icon.padding_left=10 \
                         label.color=$GREY_3 \
                         label.padding_right=10 \
                         "${ISLAND_POPUP[@]}" \
                         popup.align=center \
                         popup.horizontal=on \
                         script="$LAYOUT_DIR/plugins/battery.sh" \
                         click_script="$CLICK" \
           --subscribe battery system_woke power_source_change mouse.exited.global

mode=(
  icon.font="SF Pro:Semibold:15.0"
  icon.padding_left=14
  icon.padding_right=14
  icon.color=$GREY_2
  label.drawing=off
)
sketchybar --add item battery.low popup.battery \
           --set battery.low "${mode[@]}" icon=􀥲 click_script="$CLICK 1" \
           --add item battery.normal popup.battery \
           --set battery.normal "${mode[@]}" icon=􀋦 click_script="$CLICK 0"
