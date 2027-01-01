#!/bin/bash
# Makes colours from the wallpaper and passes them on to every app below. wallpaper-watch runs
# it at login, when the wallpaper changes and when macOS switches between light and dark.
#
#   sync.sh [force]
#
# Does nothing but the window border if neither the wallpaper nor light/dark changed. The files
# themes.py makes are in ~/.cache/wallpaper, next to sync.log, which says what went wrong last.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HOME/.cache/wallpaper"
STAMP="$OUT/stamp"
WM_HOME="${WALLPAPER_MACHINE_HOME:-$HOME/Library/Application Support/WallpaperMachine}"
mkdir -p "$OUT"
[ -t 2 ] || exec 2>"$OUT/sync.log"

# -- which wallpaper ------------------------------------------------------------

# Identity of the wallpaper: WallpaperMachine's id while that runs, else the desktop picture
current_key() {
  if [ -s "$WM_HOME/status.json" ] && pgrep -xq WallpaperMachine; then
    jq -r '[.displays[] | select(.wallpaperID != null)][0].wallpaperID // empty' "$WM_HOME/status.json" 2>/dev/null \
      | sed 's/^/wm:/'
  else
    "$HERE/bin/wallpaper-watch" picture | sed 's/^/pic:/'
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

# -- the apps -------------------------------------------------------------------

# put <file> <place>: copy it there if it differs, whole, so no app reads half a file.
# Fails if there was nothing to do.
put() {
  [ -s "$OUT/$1" ] && ! cmp -s "$OUT/$1" "$2" || return 1
  cp "$OUT/$1" "$2.new" && mv "$2.new" "$2"
}

islet() { [ -d ~/.config/islet ] && put islet.json ~/.config/islet/colors.json; }

# zed: as the theme "Wallpaper"; open windows change along
zed() { [ -d ~/.config/zed ] && mkdir -p ~/.config/zed/themes && put zed.json ~/.config/zed/themes/wallpaper.json; }

# btop: as the theme "wallpaper". SIGUSR2 has open btops read it again.
btop() {
  [ -d ~/.config/btop ] && mkdir -p ~/.config/btop/themes \
    && put btop.theme ~/.config/btop/themes/wallpaper.theme && pkill -USR2 -xU "$(id -u)" btop
}

# obsidian: as the CSS snippet wallpaper-colors in every vault. Obsidian reloads an enabled
# snippet when it changes; turning it on (Settings > Appearance > CSS snippets) is up to you.
obsidian() {
  local list="$HOME/Library/Application Support/obsidian/obsidian.json" vault
  [ -s "$list" ] || return 0
  jq -r '.vaults[].path' "$list" 2>/dev/null | while IFS= read -r vault; do
    ls "$vault/.obsidian" >/dev/null || continue     # says why, if macOS does not allow it
    mkdir -p "$vault/.obsidian/snippets"
    put obsidian.css "$vault/.obsidian/snippets/wallpaper-colors.css"
  done
}

# zen: into every profile whose userChrome.css uses the --canvas-* colours. The local Sine mod
# "wallpaper-sync" (chrome/sine-mods/wallpaper-sync) reloads them in open windows.
zen() {
  local chrome
  for chrome in "$HOME/Library/Application Support/zen/Profiles/"*/chrome; do
    grep -qs -- '--canvas-' "$chrome/userChrome.css" && put zen.css "$chrome/zen-wallpaper.css"
  done
}

# darkreader: parchment for Zen, into every profile with the local Sine mod "wallpaper-sync":
# the colours for Dark Reader (web pages) and a stylesheet for Zen's own about: pages. Its
# darkreader-sync.sys.mjs writes the first into Dark Reader and loads the second.
darkreader() {
  local chrome
  for chrome in "$HOME/Library/Application Support/zen/Profiles/"*/chrome; do
    [ -d "$chrome/sine-mods/wallpaper-sync" ] || continue
    put darkreader.json "$chrome/zen-darkreader.json"
    put zen-pages.css "$chrome/zen-pages.css"
  done
  return 0
}

# vesktop: as the theme "Wallpaper" (wallpaper.theme.css). Vesktop reloads a theme when its
# file changes; turning it on (Settings > Vencord > Themes) is up to you.
vesktop() {
  local dir="$HOME/Library/Application Support/vesktop/themes"
  [ -d "$dir" ] && put vesktop.css "$dir/wallpaper.theme.css"
}

# rex: import both schemes into every open Rex app, "rex-wallpaper" as its dark theme and
# "rex-wallpaper-light" as its light one (each named after its file), and let Rex switch between
# them with macOS. Only the slots are set: client.theme.change would pin Rex to one appearance.
# Rex only takes actions from outside with Remote Control on (Rex Settings > General); without it
# this does nothing.
rex() {
  local rex app mode file
  rex="$(type -P rex)"
  [ -x "$rex" ] || rex="/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
  [ -x "$rex" ] || return 0
  "$rex" --autostart=false --timeout 5s client ls --json 2>/dev/null \
    | jq -r '.clients[] | select(.info.kind == "app") | .client_id' \
    | while IFS= read -r app; do
        for mode in dark light; do
          file=rex-wallpaper; [ $mode = light ] && file=rex-wallpaper-light
          "$rex" --autostart=false --timeout 5s -C "$app" do client.theme.import path="$OUT/$file" >/dev/null 2>&1 \
            && "$rex" --autostart=false --timeout 5s -C "$app" do client.setting.themes.$mode.palette value=$file >/dev/null 2>&1
        done
      done
}

# fastfetch <image> <temporary folder>: the middle of the wallpaper as pixel art, for its logo.
# 56x72 squares of 6 pixels with a gap of 2 fill 32x18 characters of 7x16 points on a Retina
# screen, so nothing is stretched. Keep both numbers even, or it blurs on a normal screen.
fastfetch() {
  local w=56 h=72 size side
  size="$(sips -g pixelWidth -g pixelHeight "$1" 2>/dev/null | awk '/pixel/ { print $2 }' | xargs)"
  [ -n "$size" ] || return 1
  if [ $(( ${size% *} * h )) -ge $(( ${size#* } * w )) ]; then side=(--resampleHeight $h); else side=(--resampleWidth $w); fi
  sips -s format bmp "${side[@]}" "$1" --out "$2/p.bmp" >/dev/null 2>&1 \
    && sips --cropToHeightWidth $h $w "$2/p.bmp" >/dev/null 2>&1 \
    && python3 -B "$HERE/pixelart.py" "$2/p.bmp" "$OUT/wallpaper.png" 6 2 12
}

# borders: the outline of the focused window (JankyBorders). Starts it if it isn't running.
borders() {
  local tool look
  tool="$(type -P borders)" && [ -s "$OUT/borders" ] || return 0
  look=(style=round width=4.0 hidpi=on active_color="$(cat "$OUT/borders")" inactive_color=0x00000000)
  if pgrep -xq borders; then "$tool" "${look[@]}"; else nohup "$tool" "${look[@]}" >/dev/null 2>&1 & fi
}

# Neovim needs nothing here: it watches nvim.lua itself (nvim/lua/plugins/colorscheme.lua).

# -- all of it ------------------------------------------------------------------

sync_now() {
  local key=$1 src tmp img ok
  echo "$key" > "$STAMP"     # stamp first, so a wallpaper that can't be read isn't tried again and again
  src="$(source_file "${key%|*}")"
  [ -n "$src" ] && [ -f "$src" ] || { echo "no image for ${key%|*}" >&2; return 1; }
  tmp="$(mktemp -d)"
  img="$src"
  case "$(echo "${src##*.}" | tr A-Z a-z)" in
    jpg|jpeg|png|gif|webp|heic|tif|tiff|bmp) ;;
    *)  # video or web wallpaper: let Quick Look render a still frame
        qlmanage -t -s 512 -o "$tmp" "$src" >/dev/null 2>&1
        img="$(ls "$tmp"/*.png 2>/dev/null | head -1)" ;;
  esac
  [ -f "$img" ] && sips -s format bmp -z 48 48 "$img" --out "$tmp/w.bmp" >/dev/null 2>&1 \
    && python3 -B "$HERE/themes.py" "$tmp/w.bmp" "$OUT" "$(appearance)"
  ok=$?
  if [ $ok -eq 0 ]; then
    islet; zed; btop; zen; darkreader; obsidian; vesktop
    rex &                    # in the background, so a slow or closed Rex never holds this up
    fastfetch "$img" "$tmp"
  fi
  rm -rf "$tmp"
  return $ok
}

KEY="$(current_key)"
if [ -n "$KEY" ]; then
  KEY="$KEY|$(appearance)"
  if [ "$1" = force ] || [ "$KEY" != "$(cat "$STAMP" 2>/dev/null)" ]; then sync_now "$KEY"; fi
fi
borders
exit 0
