#!/bin/bash
# The window manager as the bar sees it. Takes the few aerospace commands the layouts
# use and answers them from OmniWM while that is running, else from AeroSpace, so every
# layout works with both:
#   wm.sh list-workspaces --focused | --all
#   wm.sh list-windows --all | --focused --format '<%{workspace} %{tab} %{app-name}>'
#   wm.sh workspace <n>
#   wm.sh workspace-back-and-forth
# Windows of pop-up apps (popup lines in omniwm/init.luau) are left out of
# list-windows --all, as they belong to no workspace. For those, OmniWM only:
#   wm.sh popups                    one "<slot> <tab> <bundle id>" line per pop-up app
#   wm.sh popup-visible             slot number of the pop-up on screen, if any
#   wm.sh popup <slot> <bundle id>  show or hide it; opens the app if it has no window
# OmniWM needs ipcEnabled = true; omniwm/init.luau sends the bar its events.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
if ! pgrep -xq OmniWM; then
  case "$1" in popup*) exit 0 ;; esac
  exec aerospace "$@"
fi

query() { omniwmctl query "$@" --format json 2>/dev/null; }

case "$1 $2" in
  "popups "*)
    sed -nE 's/^popup\(.*bundleId = "([^"]+)", *slot = ([0-9]+).*/\2	\1/p' "$HOME/.config/omniwm/init.luau" ;;
  "popup-visible "*)
    query windows --scratchpad | jq -r '[.result.payload.windows[] | select(.isVisible) | .scratchpadIndex] | unique[]' ;;
  "popup "*)
    n=$(query windows --bundle-id "$3" | jq '.result.payload.windows | length')
    if [ "${n:-0}" -gt 0 ]; then omniwmctl command scratchpad toggle "$2" >/dev/null
    else open -b "$3"; fi ;;
  "list-workspaces --focused")
    query workspaces --focused | jq -r '.result.payload.workspaces[].rawName' ;;
  "list-workspaces --all")
    query workspaces | jq -r '.result.payload.workspaces[].rawName' ;;
  "list-windows --all"|"list-windows --focused")
    [ "$2" = --focused ] && only=--focused || only=
    query windows $only | jq -r --arg only "$only" --arg f "${4:-%{app-name\}}" '.result.payload.windows[]
      | select($only != "" or (.isScratchpad | not))
      | (.workspace.rawName // "") as $ws | (.app.name // "") as $app
      | $f | split("%{workspace}") | join($ws) | split("%{tab}") | join("\t")
      | split("%{app-name}") | join($app)' ;;
  "workspace "*)
    omniwmctl command switch-workspace "$2" >/dev/null ;;
  "workspace-back-and-forth "*)
    omniwmctl command switch-workspace back-and-forth >/dev/null ;;
  *)
    echo "wm.sh: not supported with OmniWM: $*" >&2; exit 1 ;;
esac
