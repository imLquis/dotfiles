#!/bin/bash
# Toggle the wallpaper veil (fake window transparency).
#   veil.sh             toggle on/off
#   veil.sh on|off      force
#   veil.sh 0.2         (re)start at that strength, 0..1
# Default strength comes from VEIL_OPACITY (0.06 if unset).
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
BIN="$DIR/bin/veil"
[ -x "$BIN" ] || "$DIR/build.sh" >/dev/null || exit 1

running() { pgrep -xq veil; }
start() { running && pkill -x veil; nohup "$BIN" --opacity "${1:-${VEIL_OPACITY:-0.06}}" >/dev/null 2>&1 & }

case "$1" in
  on)       start ;;
  off)      pkill -x veil ;;
  "")       if running; then pkill -x veil; else start; fi ;;
  [0-9.]*)  start "$1" ;;
  *)        echo "usage: veil.sh [on|off|0..1]" >&2; exit 2 ;;
esac
