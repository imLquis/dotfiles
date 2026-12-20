#!/bin/bash
sketchybar --set "$NAME" label="$(date +'%H:%M:%S')" \
           --set hud_date label="$(date +'%Y.%m.%d %a' | tr '[:lower:]' '[:upper:]')"
