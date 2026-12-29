#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
NCPU=$(sysctl -n hw.ncpu 2>/dev/null); [ "${NCPU:-0}" -gt 0 ] 2>/dev/null || NCPU=1
CPU=$(ps -A -o %cpu= | awk -v n="$NCPU" '{s+=$1} END {printf "%d", s/n}')
FREE=$(memory_pressure -Q 2>/dev/null | awk -F': ' '/free percentage/{gsub("%","",$2); print $2}')
MEM=$(( 100 - ${FREE:-0} ))
ccol=$GREY_4; [ "$CPU" -ge 80 ] && ccol=$WHITE
mcol=$GREY_4; [ "$MEM" -ge 85 ] && mcol=$WHITE
sketchybar --set hud_cpu label="$(printf '%03d' "$CPU")%" label.color=$ccol \
           --set hud_mem label="$(printf '%03d' "$MEM")%" label.color=$mcol
