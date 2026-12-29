#!/bin/bash
# i3status-style line. Time every second; the rest every 5 s (cached in /tmp).
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
args=(--set i3_time label="$(date +'%Y-%m-%d %H:%M:%S')")

if [ "$SENDER" = "volume_change" ]; then
  args+=(--set i3_vol label="VOL: $INFO%")
fi

STAMP=/tmp/sketchybar_i3status.$UID
NOW=$(date +%s); LAST=$(cat "$STAMP" 2>/dev/null || echo 0)
if [ $((NOW - LAST)) -ge 5 ] || [ "$SENDER" = "forced" ] || [ "$SENDER" = "power_source_change" ]; then
  echo "$NOW" > "$STAMP"
  NCPU=$(sysctl -n hw.ncpu 2>/dev/null); [ "${NCPU:-0}" -gt 0 ] 2>/dev/null || NCPU=1
  CPU=$(ps -A -o %cpu= | awk -v n="$NCPU" '{s+=$1} END {printf "%02d", s/n}')
  FREE=$(memory_pressure -Q 2>/dev/null | awk -F': ' '/free percentage/{gsub("%","",$2); print $2}')
  MEM=$(( 100 - ${FREE:-0} ))
  INFO_B="$(pmset -g batt)"
  PCT="$(echo "$INFO_B" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
  if echo "$INFO_B" | grep -q 'AC Power'; then BST=CHR; BCOL=$ACC_GREEN
  elif [ "${PCT:-100}" -le 20 ]; then BST=BAT; BCOL=$ACC_RED
  else BST=BAT; BCOL=$GREY_4; fi
  VOL=$(osascript -e 'output volume of (get volume settings)' 2>/dev/null)
  args+=(--set i3_cpu label="CPU: $CPU%"
         --set i3_mem label="MEM: $MEM%"
         --set i3_bat label="$BST ${PCT:-?}.00%" label.color=$BCOL)
  [ -n "$VOL" ] && [ "$SENDER" != "volume_change" ] && args+=(--set i3_vol label="VOL: $VOL%")
fi
sketchybar "${args[@]}"
