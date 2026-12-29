#!/bin/bash

# Updates the clock item ($NAME) and the date item next to it.
sketchybar --set "$NAME" label="$(date +'%H : %M')" \
           --set date label="$(date +'%a, %b %-d')"
