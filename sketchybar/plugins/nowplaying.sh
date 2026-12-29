#!/bin/bash
# Shared Apple Music "now playing" helpers for the capsule, bento and pebble
# layouts. Source it, then call np_read (and np_art for the cover).
# Never launches Music: everything is skipped while it isn't running.
#
#   np_read   sets NP_STATE (playing|paused|stopped|off), NP_TITLE, NP_ARTIST,
#             NP_ALBUM, NP_POS and NP_DUR (whole seconds), NP_PCT (0-100)
#   np_art [px]  prints the path of the current cover as a 64 px JPEG, or that
#             size (cached per album), or nothing when the track has no artwork
#   np_ctl    toggle | next | prev | seek <percent> | vol <delta>

NP_CACHE="$HOME/.cache/sketchybar"

np_read() {
  NP_STATE=off NP_TITLE="" NP_ARTIST="" NP_ALBUM="" NP_POS=0 NP_DUR=0 NP_PCT=0
  pgrep -xq Music || return 1
  local out
  # Fields are split by the ASCII unit separator, so empty ones (no album) survive.
  out="$(osascript 2>/dev/null <<'OSA'
set us to character id 31
tell application "Music"
  set s to player state as text
  if s is "stopped" then return s
  set t to current track
  set {nm, ar, al} to {"", "", ""}
  set {p, d} to {0, 0}
  try
    set nm to name of t
    set ar to artist of t
    set al to album of t
  end try
  try
    set p to (player position) as integer
    set d to (duration of t) as integer
  end try
  return s & us & nm & us & ar & us & al & us & p & us & d
end tell
OSA
)"
  [ -n "$out" ] || return 1
  IFS=$'\x1f' read -r NP_STATE NP_TITLE NP_ARTIST NP_ALBUM NP_POS NP_DUR <<< "$out"
  case "$NP_POS" in ''|*[!0-9]*) NP_POS=0 ;; esac
  case "$NP_DUR" in ''|*[!0-9]*) NP_DUR=0 ;; esac
  [ "$NP_DUR" -gt 0 ] && NP_PCT=$(( NP_POS * 100 / NP_DUR ))
  [ "$NP_STATE" = playing ] || [ "$NP_STATE" = paused ]
}

np_art() {
  [ -n "$NP_TITLE" ] || return 1
  local key path
  key="$(printf '%s|%s' "$NP_ARTIST" "$NP_ALBUM" | md5 -q)"
  path="$NP_CACHE/art_$key${1:+_$1}.jpg"
  if [ ! -s "$path" ]; then
    mkdir -p "$NP_CACHE"
    find "$NP_CACHE" -maxdepth 1 -name 'art_*.jpg' ! -name "art_$key*.jpg" -delete 2>/dev/null
    osascript - "$path.tmp" >/dev/null 2>&1 <<'OSA'
on run argv
  set p to item 1 of argv
  tell application "Music"
    if (count of artworks of current track) is 0 then return
    set d to raw data of artwork 1 of current track
  end tell
  set f to open for access (POSIX file p) with write permission
  try
    set eof f to 0
    write d to f
  end try
  close access f
end run
OSA
    # Normalise to a 64 px JPEG: layouts scale it (0.375 = 24 pt, 0.28 = 18 pt)
    [ -s "$path.tmp" ] && sips -s format jpeg -Z "${1:-64}" "$path.tmp" --out "$path" >/dev/null 2>&1
    rm -f "$path.tmp"
  fi
  [ -s "$path" ] && echo "$path"
}

np_ctl() {
  case "$1" in
    toggle) osascript -e 'tell application "Music" to playpause' ;;
    next)   osascript -e 'tell application "Music" to next track' ;;
    prev)   osascript -e 'tell application "Music" to previous track' ;;
    seek)   np_read && [ "$NP_DUR" -gt 0 ] && \
              osascript -e "tell application \"Music\" to set player position to $(( NP_DUR * ${2:-0} / 100 ))" ;;
    vol)    osascript -e "tell application \"Music\" to set sound volume to (sound volume + (${2:-0}))" ;;
  esac >/dev/null 2>&1
}

# Called as a script (click_script="$PLUGIN_DIR/nowplaying.sh toggle"): run a control
if [ "${BASH_SOURCE[0]}" = "$0" ] && [ -n "$1" ]; then
  np_ctl "$@"
  sketchybar --trigger music_change >/dev/null 2>&1
fi
