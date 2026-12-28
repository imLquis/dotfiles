#!/bin/bash
# Agenda island, left of the clock: the event going on now, else the next one in
# the coming 12 hours.  [ ●  Standup  in 12 min ]
# Left-click: today's events. Right-click: join the shown event's call, else open Calendar.
# Data: plugins/calendar.sh. Right items stack leftwards, so the time comes first.
sketchybar --add event calendar_update

CLICK="$LAYOUT_DIR/plugins/agenda_click.sh"
sketchybar --add item agenda.when right \
           --set agenda.when drawing=off \
                             icon.drawing=off \
                             label.color=$GREY_3 \
                             label.padding_right=10 \
                             click_script="$CLICK" \
           --add item agenda right \
           --set agenda icon=● \
                        icon.font="SF Pro:Regular:9.0" \
                        icon.color=$GREY_2 \
                        icon.padding_left=10 icon.padding_right=4 \
                        label="No events" \
                        label.max_chars=24 \
                        scroll_texts=on \
                        label.scroll_duration=150 \
                        "${ISLAND_POPUP[@]}" \
                        update_freq=60 \
                        script="$LAYOUT_DIR/plugins/agenda.sh" \
                        click_script="$CLICK" \
           --subscribe agenda calendar_update system_woke mouse.exited.global
