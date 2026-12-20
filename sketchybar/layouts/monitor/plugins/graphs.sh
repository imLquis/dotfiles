#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
NCPU=$(sysctl -n hw.ncpu 2>/dev/null); [ "${NCPU:-0}" -gt 0 ] 2>/dev/null || NCPU=1
CPU=$(ps -A -o %cpu= | awk -v n="$NCPU" '{s+=$1} END {v=s/n; if (v>100) v=100; printf "%d", v}')
FREE=$(memory_pressure -Q 2>/dev/null | awk -F': ' '/free percentage/{gsub("%","",$2); print $2}')
MEM=$(( 100 - ${FREE:-0} ))
ccol=$GREY_4; [ "$CPU" -ge 80 ] && ccol=$WHITE
sketchybar --push cpu_graph "$(awk -v v="$CPU" 'BEGIN{printf "%.2f", v/100}')" \
           --set cpu_graph label="$(printf '%2d' "$CPU")%" label.color=$ccol \
           --push mem_graph "$(awk -v v="$MEM" 'BEGIN{printf "%.2f", v/100}')" \
           --set mem_graph label="$(printf '%2d' "$MEM")%"
