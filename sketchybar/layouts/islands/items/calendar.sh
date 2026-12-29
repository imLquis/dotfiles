#!/bin/bash
# Left-click: this month. Right-click: Calendar.
sketchybar --add item calendar right \
           --set calendar icon=􀧞 \
                          icon.color=$GREY_3 \
                          icon.padding_left=10 \
                          label.color=$WHITE \
                          label.padding_right=10 \
                          update_freq=15 \
                          script="$LAYOUT_DIR/plugins/calendar.sh" \
                          click_script="$LAYOUT_DIR/plugins/calendar_click.sh" \
           --subscribe calendar system_woke

# Called by bar.sh once the island exists. The picture is set on opening.
calendar_popup() {
  sketchybar --add item clock.month popup.clock_island \
             --set clock.month icon.drawing=off label.drawing=off \
                               padding_left=0 padding_right=0 \
                               background.drawing=on \
                               background.color=$TRANSPARENT \
                               background.image.drawing=on \
                               background.image.scale=0.5 \
                               click_script="open -a Calendar; $LAYOUT_DIR/plugins/popup.sh"
}
