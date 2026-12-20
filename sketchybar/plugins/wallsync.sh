#!/bin/bash
# Follows the wallpaper: pulls a palette from whatever WallpaperMachine is
# showing (or the normal macOS desktop picture) and writes
#   ~/.cache/sketchybar/wallpaper_colors.sh   used by the "auto" theme
#   ~/.cache/sketchybar/rex-wallpaper         Ghostty-format scheme for rex
#
#   wallsync.sh          check: sync only if the wallpaper or the light/dark mode
#                        changed (the bar runs this every 10 s and on every
#                        appearance change; it is just a string compare)
#   wallsync.sh sync     sync now
# If the active SketchyBar theme is "auto", the bar reloads with the new colours.

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
CACHE="$HOME/.cache/sketchybar"
WM_HOME="${WALLPAPER_MACHINE_HOME:-$HOME/Library/Application Support/WallpaperMachine}"
STATUS="$WM_HOME/status.json"
STAMP="$CACHE/wallsync.stamp"
mkdir -p "$CACHE"

# Identity of the current wallpaper: WallpaperMachine's id, else the desktop picture path
current_key() {
  if [ -s "$STATUS" ] && pgrep -xq WallpaperMachine; then
    jq -r '[.displays[] | select(.wallpaperID != null)][0].wallpaperID // empty' "$STATUS" 2>/dev/null \
      | sed 's/^/wm:/'
  else
    osascript -e 'tell application "System Events" to get picture of desktop 1' 2>/dev/null \
      | sed 's/^/pic:/'
  fi
}

# library_root: where WallpaperMachine keeps installed wallpapers (it can be moved)
library_root() {
  local moved
  moved="$(jq -r '.path // .storagePath // .url // empty' "$WM_HOME/StorageLocation.json" 2>/dev/null)"
  moved="${moved#file://}"
  if [ -n "$moved" ] && [ -d "$moved" ]; then echo "$moved"; else echo "$WM_HOME"; fi
}

# source_file <key>: an image or video file that shows the wallpaper
source_file() {
  local key=$1 dir f
  case "$key" in
    pic:*) echo "${key#pic:}"; return ;;
    wm:*)  dir="$(find "$(library_root)/Library" -maxdepth 2 -type d -name "${key#wm:}" 2>/dev/null | head -1)" ;;
  esac
  [ -d "$dir" ] || return 1
  f="$(jq -r '.preview // empty' "$dir/project.json" 2>/dev/null)"         # Wallpaper Engine still
  [ -n "$f" ] && [ -f "$dir/$f" ] && { echo "$dir/$f"; return; }
  f="$(ls "$dir"/preview.* 2>/dev/null | head -1)"
  [ -n "$f" ] && { echo "$f"; return; }
  f="$(jq -r '.file // empty' "$dir/project.json" 2>/dev/null)"            # the video / picture itself
  [ -n "$f" ] && [ -f "$dir/$f" ] && { echo "$dir/$f"; return; }
  find "$dir" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
       -o -iname '*.gif' -o -iname '*.webp' -o -iname '*.mp4' -o -iname '*.mov' -o -iname '*.webm' \) | head -1
}

# appearance: macOS light or dark mode (AppleInterfaceStyle is only set in dark mode)
appearance() {
  [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = Dark ] && echo dark || echo light
}

# bar_edge: which edge of the screen the bar sits on, so the palette measures the
# part of the wallpaper behind it (theme.sh position, else the layout's own placement)
bar_edge() {
  local pos layout
  pos="$(cat "$HOME/.cache/sketchybar_position" 2>/dev/null)"
  if [ -z "$pos" ] || [ "$pos" = auto ]; then
    layout="$(cat "$HOME/.cache/sketchybar_layout" 2>/dev/null)"
    pos="$(cat "$CONFIG_DIR/layouts/$layout/default_position" 2>/dev/null)"
  fi
  case "$pos" in top|bottom|left|right) echo "$pos" ;; *) echo top ;; esac
}

sync_now() {
  local key=$1 src tmp img
  echo "$key" > "$STAMP"     # stamp first, so a wallpaper that can't be read isn't retried every 10 s
  src="$(source_file "${key%|*}")"
  [ -n "$src" ] && [ -f "$src" ] || { echo "wallsync: no image for ${key%|*}" >&2; return 1; }
  tmp="$(mktemp -d)"
  img="$src"
  case "$(echo "${src##*.}" | tr A-Z a-z)" in
    jpg|jpeg|png|gif|webp|heic|tif|tiff|bmp) ;;
    *)  # video or web wallpaper: let Quick Look render a still frame
        qlmanage -t -s 512 -o "$tmp" "$src" >/dev/null 2>&1
        img="$(ls "$tmp"/*.png 2>/dev/null | head -1)" ;;
  esac
  [ -f "$img" ] && sips -s format bmp -z 48 48 "$img" --out "$tmp/w.bmp" >/dev/null 2>&1 \
    && /usr/bin/env python3 -I "$CONFIG_DIR/plugins/wallpalette.py" "$tmp/w.bmp" "$CACHE" "$(bar_edge)" "$(appearance)"
  local ok=$?
  rm -rf "$tmp"
  [ $ok -eq 0 ] || return 1
  [ "$(cat "$HOME/.cache/sketchybar_theme" 2>/dev/null)" = auto ] && sketchybar --reload
  return 0
}

KEY="$(current_key)"
[ -n "$KEY" ] || exit 0
KEY="$KEY|$(appearance)"      # a light/dark switch counts as a change too
if [ "$1" = sync ] || [ "$KEY" != "$(cat "$STAMP" 2>/dev/null)" ]; then
  sync_now "$KEY"
fi
