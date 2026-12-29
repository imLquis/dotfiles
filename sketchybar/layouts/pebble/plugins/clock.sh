#!/bin/bash
# Time and date for the clock pebble (volume and battery update themselves)
sketchybar --set clk.time label="$(date +'%H:%M')" \
           --set clk.date label="$(date +'%a %-d %b')"
