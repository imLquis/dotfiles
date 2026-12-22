#!/bin/bash
# Calendar pebble, left of the clock: the event going on now, else the next one
# in the coming 12 hours. Hidden when there is none.
#   [ ●  Standup  in 12 min ]
# The dot takes the calendar's colour. Click: join the call if the event has a
# meeting link, else open Calendar. Data: plugins/calendar.sh.
# Right items stack leftwards, so the spacer and the time are added first.
sketchybar --add event calendar_update

SCRIPT="$LAYOUT_DIR/plugins/calendar.sh"

sketchybar --add item cal.gap right \
           --set cal.gap drawing=off width=8 icon.drawing=off label.drawing=off \
           \
           --add item cal.when right \
           --set cal.when drawing=off \
                          icon.drawing=off \
                          label.color=$GREY_3 \
                          label.padding_left=2 label.padding_right=10 \
                          update_freq=120 \
                          script="$SCRIPT" \
                          click_script="$SCRIPT click" \
           --subscribe cal.when calendar_update system_woke \
           \
           --add item cal.title right \
           --set cal.title drawing=off \
                           icon.drawing=off \
                           label.max_chars=24 \
                           scroll_texts=on \
                           label.scroll_duration=150 \
                           label.padding_left=2 label.padding_right=4 \
                           click_script="$SCRIPT click" \
           \
           --add item cal.dot right \
           --set cal.dot drawing=off \
                         icon=● \
                         icon.font="SF Pro:Regular:9.0" \
                         icon.padding_left=10 icon.padding_right=2 \
                         label.drawing=off \
                         click_script="$SCRIPT click"
