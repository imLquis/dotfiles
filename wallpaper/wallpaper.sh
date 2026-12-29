#!/bin/bash
# Colours from the wallpaper, for every app (see sync.sh).
#   wallpaper.sh on      follow the wallpaper, now and after every login
#   wallpaper.sh off     stop, and don't start at login
#   wallpaper.sh sync    make the colours anew
#   wallpaper.sh         say whether it is on
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
BIN="$DIR/bin/wallpaper-watch"
LABEL=local.wallpaper-watch
AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"
ME="gui/$(id -u)"

case "$1" in
  on)
    [ -x "$BIN" ] || "$DIR/build.sh" || exit 1
    mkdir -p "$(dirname "$AGENT")"
    # AbandonProcessGroup: the window border goes on when the watcher stops
    cat > "$AGENT" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$BIN</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>AbandonProcessGroup</key><true/>
</dict></plist>
P
    launchctl bootout "$ME/$LABEL" 2>/dev/null && sleep 1
    launchctl bootstrap "$ME" "$AGENT" && echo on ;;
  off)
    launchctl bootout "$ME/$LABEL" 2>/dev/null
    rm -f "$AGENT"
    echo off ;;
  sync) [ -x "$BIN" ] || "$DIR/build.sh" || exit 1; exec "$DIR/sync.sh" force ;;
  "")   launchctl print "$ME/$LABEL" >/dev/null 2>&1 && echo on || echo off ;;
  *)    echo "usage: wallpaper.sh [on|off|sync]" >&2; exit 2 ;;
esac
