#!/bin/bash
# Main + stack layout for AeroSpace, run when a new window appears
# (on-window-detected in aerospace.toml):
#   1 window    full width
#   2 windows   main window on the left (2/3 of the width by default), the other right
#   3+ windows  main keeps the left side, the others stack top to bottom on the right
# It only acts when a window is added, so resizing or rearranging by hand
# afterwards is left alone until the next new window. Floating windows are ignored.
#
#   main-stack.sh            arrange the new window's workspace (AEROSPACE_WINDOW_ID),
#                            or the focused one when run by hand; does nothing while off
#   main-stack.sh <ws>       arrange workspace <ws>
#   main-stack.sh cycle [ws] switch the main width of the focused workspace (or <ws>)
#                            between 2/3 and 1/2 (Ctrl-Alt-M). Each workspace keeps its own choice.
#   main-stack.sh toggle     switch main + stack on or off (Ctrl-Alt-Shift-M). Off puts
#                            every workspace back to AeroSpace's even side-by-side tiles
#                            and leaves new windows alone; on arranges every workspace again.
# Main is the focused window when switching on, and stays that window as others open.
#
# State in ~/.cache: aerospace-main-stack (on unless it says off),
# aerospace-main-stack.mains and .ratios ("<ws> <value>" lines per workspace),
# aerospace-main-stack.widths ("<monitor name>|<usable width>" lines).

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"   # AeroSpace starts this with a bare PATH
DEFAULT_RATIO=2/3                # main window's share of the width on a new workspace
CONF="$HOME/.config/aerospace/aerospace.toml"
STATE="$HOME/.cache/aerospace-main-stack"
MAINS="$STATE.mains"
RATIOS="$STATE.ratios"
WIDTHS="$STATE.widths"

is_on() { [ "$(cat "$STATE" 2>/dev/null)" != off ]; }

# Per-workspace values: get <file> <ws>, put <file> <ws> <value>
get() { sed -n "s/^$2 //p" "$1" 2>/dev/null | head -1; }
put() { { grep -v "^$2 " "$1" 2>/dev/null; echo "$2 $3"; } > "$1.tmp" && mv "$1.tmp" "$1"; }
ratio() { local r; r=$(get "$RATIOS" "$1"); echo "${r:-$DEFAULT_RATIO}"; }

# gaps.outer.left + gaps.outer.right + gaps.inner.horizontal (plain numbers in the
# config; theme.sh rewrites the outer ones when the bar moves)
gap() { sed -n "s/^$1 *= *\([0-9][0-9]*\).*/\1/p" "$CONF" | head -1; }

# Usable width of a monitor, from AppKit. Asking AppKit takes ~0.2 s, so the answer is
# kept per monitor name and the cache is refreshed in the background after each use,
# which picks up a resolution change by the next run.
measure() {   # measure <nsscreen id> <monitor name>
  local w
  w="$(osascript -l JavaScript -e "ObjC.import('AppKit');
    \$.NSScreen.screens.objectAtIndex($1 - 1).visibleFrame.size.width" 2>/dev/null)"
  [ -n "$w" ] && put "$WIDTHS" "$2|" "${w%.*}"
  echo "${w%.*}"
}
monitor_width() {   # monitor_width <nsscreen id> <monitor name>
  local w; w=$(get "$WIDTHS" "$2|")
  if [ -n "$w" ]; then
    ( measure "$1" "$2" >/dev/null & )
    echo "$w"
  else
    measure "$1" "$2"
  fi
}

# Width the main window gets on <ws> with its <monitor>: share of the usable width
# minus the gaps around and between the two columns
main_width() {   # main_width <ws> <nsscreen id> <monitor name>
  local w r gaps
  w=$(monitor_width "${2:-1}" "$3"); [ -n "$w" ] || return 1
  r=$(ratio "$1")
  gaps=$(( $(gap 'gaps\.outer\.left') + $(gap 'gaps\.outer\.right') + $(gap 'gaps\.inner\.horizontal') ))
  echo $(( (w - ${gaps:-30}) * ${r%/*} / ${r#*/} ))
}

# Reads the tiled windows of <ws> into IDS, and its monitor into SCREEN and MONITOR
read_ws() {
  local id layout s m
  IDS=(); SCREEN=""; MONITOR=""
  while IFS='|' read -r id layout s m; do
    SCREEN=$s; MONITOR=$m
    [ "$layout" = floating ] || IDS+=("$id")
  done < <(aerospace list-windows --workspace "$1" \
             --format '%{window-id}|%{window-layout}|%{monitor-appkit-nsscreen-screens-id}|%{monitor-name}')
}
on_ws() { [[ " ${IDS[*]} " == *" $1 "* ]]; }

# arrange <ws> [preferred main] [new window]: main window on the left, the rest
# stacked on the right. Main is the preferred window if it is on <ws>, else the
# one remembered for <ws>, else the focused window there, never the window that just
# opened unless it is alone.
arrange() {
  local ws=$1 want=$2 new=$3 main c focused width
  read_ws "$ws"
  [ "${#IDS[@]}" -ge 2 ] || return 0

  focused="$(aerospace list-windows --focused --format '%{window-id}|%{workspace}' 2>/dev/null)"
  [ "${focused#*|}" = "$ws" ] && focused="${focused%%|*}" || focused=""
  for c in "$want" "$(get "$MAINS" "$ws")" "$focused" "${IDS[@]}"; do
    [ -n "$c" ] && [ "$c" != "$new" ] && on_ws "$c" && { main=$c; break; }
  done
  put "$MAINS" "$ws" "$main"
  width=$(main_width "$ws" "$SCREEN" "$MONITOR")   # before the moves, while nothing changes

  # Every window in one column, then the main window out of it to the left:
  #   (a / b / main / c)  ->  [main | (a / b / c)]
  # Moving past the workspace edge wraps the column in a new row (AeroSpace's
  # create-implicit-container), so the list order of the windows doesn't matter.
  aerospace flatten-workspace-tree --workspace "$ws"
  aerospace layout --workspace "$ws" --root v_tiles 2>/dev/null
  aerospace move --window-id "$main" --boundaries workspace --boundaries-action create-implicit-container left
  [ -n "$width" ] && aerospace resize --window-id "$main" width "$width"
}

# cycle [ws]: main width of <ws> (default: the focused workspace) 2/3 <-> 1/2. Only resizes the main window
# when it is still there; rebuilds the layout otherwise.
cycle() {
  local ws=${1:-$(aerospace list-workspaces --focused)} main width
  [ "$(ratio "$ws")" = 2/3 ] && put "$RATIOS" "$ws" 1/2 || put "$RATIOS" "$ws" 2/3
  if ! is_on; then
    osascript -e 'display notification "Turn it on with Ctrl-Alt-Shift-M" with title "Main + stack is off"' 2>/dev/null
    return
  fi
  read_ws "$ws"
  [ "${#IDS[@]}" -ge 2 ] || return 0
  main=$(get "$MAINS" "$ws")
  if [ -n "$main" ] && on_ws "$main"; then
    width=$(main_width "$ws" "$SCREEN" "$MONITOR") && aerospace resize --window-id "$main" width "$width"
  else
    arrange "$ws"
  fi
}

# restore <ws>: AeroSpace's normal layout, every window side by side at equal width
restore() {
  aerospace flatten-workspace-tree --workspace "$1"
  aerospace layout --workspace "$1" --root h_tiles 2>/dev/null
  aerospace balance-sizes --workspace "$1"
}

busy_workspaces() { aerospace list-workspaces --monitor all --empty no; }

case "$1" in
  cycle)
    cycle "$2"
    ;;
  toggle)
    if is_on; then
      echo off > "$STATE"
      for ws in $(busy_workspaces); do restore "$ws"; done
      osascript -e 'display notification "Normal AeroSpace tiling" with title "Main + stack: off"' 2>/dev/null
    else
      echo on > "$STATE"
      FOCUSED="$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null)"
      for ws in $(busy_workspaces); do arrange "$ws" "$FOCUSED"; done
      osascript -e 'display notification "Main window left, the rest stacked right" with title "Main + stack: on"' 2>/dev/null
    fi
    ;;
  "")
    is_on || exit 0
    sleep 0.1                    # let AeroSpace finish placing the new window
    # The new window: AeroSpace passes its id when it runs this from on-window-detected.
    # Arrange the workspace that window is on, which need not be the focused one.
    NEW="${AEROSPACE_WINDOW_ID:-}"
    [ -n "$NEW" ] && WS="$(aerospace list-windows --all --format '%{window-id}|%{workspace}' | sed -n "s/^$NEW|//p")"
    arrange "${WS:-$(aerospace list-workspaces --focused)}" "" "$NEW"
    ;;
  *)
    arrange "$1"
    ;;
esac
# Focus is left alone: every command above names its window or workspace.
