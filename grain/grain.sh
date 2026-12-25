#!/bin/bash
# Toggle the grain overlay.
#   grain.sh            toggle on/off
#   grain.sh on|off     force
#   grain.sh on --opacity 0.08 --size 2     options are passed to the overlay
# Default strength comes from GRAIN_OPTS, e.g. export GRAIN_OPTS="--opacity 0.05"
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
BIN="$DIR/bin/grain"
[ -x "$BIN" ] || "$DIR/build.sh" >/dev/null || exit 1

running() { pgrep -xq grain; }
start() { running && pkill -x grain; nohup "$BIN" ${GRAIN_OPTS:---opacity 0.12 --size 1} "$@" >/dev/null 2>&1 & }

case "$1" in
  on)  shift; start "$@" ;;
  off) pkill -x grain ;;
  *)   if running; then pkill -x grain; else start "$@"; fi ;;
esac
