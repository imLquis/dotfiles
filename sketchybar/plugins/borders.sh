#!/bin/bash
# Border around the focused window (JankyBorders: brew install FelixKratz/formulae/borders),
# coloured from the active SketchyBar theme. sketchybarrc runs this on every load and
# reload, so the border follows theme switches and, with the "auto" theme, the wallpaper
# (wallsync.sh reloads the bar when the wallpaper changes).
#
#   borders.sh           use ACCENT_COLOR from the environment (as sketchybarrc does)
#   borders.sh <0xAARRGGBB>   use that colour

command -v borders >/dev/null || exit 0

COLOR="${1:-$ACCENT_COLOR}"
[ -n "$COLOR" ] || COLOR=0xffbfbfbf
COLOR="0xff${COLOR: -6}"          # always fully opaque, whatever alpha the theme uses

ARGS=(style=round width=4.0 hidpi=on active_color="$COLOR" inactive_color=0x00000000)

if pgrep -xq borders; then
  borders "${ARGS[@]}"            # running instance picks up the new settings
else
  nohup borders "${ARGS[@]}" >/dev/null 2>&1 &
  disown
fi
