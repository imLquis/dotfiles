#!/bin/bash
# Shared calendar source for any layout: source it, then
#   cal_ensure      build the helper app if needed and make sure it runs
#   cal_read        read the helper's output into CAL_* variables (returns 1 if
#                   there is nothing to show)
#   cal_when        text for when the shown event is: "until 14:30", "in 12 min", "15:00"
#   cal_open        join the event's call link, or open Calendar
# The helper (calendar_agent.swift) needs Calendar access; macOS asks once.
# Layouts subscribe their item to the calendar_update event it triggers.

CAL_SRC="${CONFIG_DIR:-$HOME/.config/sketchybar}/plugins/calendar_agent.swift"
CAL_APP="$HOME/.cache/sketchybar/SketchybarCalendar.app"
CAL_BIN="$CAL_APP/Contents/MacOS/SketchybarCalendar"
CAL_FILE="$HOME/.cache/sketchybar/calendar"
CAL_TODAY="$HOME/.cache/sketchybar/calendar_today" # all of today's events, same fields
CAL_ID="sketchybar.calendar-helper"

cal_build() {
  local tmp
  tmp="$(mktemp -d)" || return 1
  mkdir -p "$tmp/app/Contents/MacOS"
  cat > "$tmp/app/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>$CAL_ID</string>
  <key>CFBundleName</key><string>SketchyBar Calendar</string>
  <key>CFBundleExecutable</key><string>SketchybarCalendar</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
  <key>NSCalendarsFullAccessUsageDescription</key>
  <string>SketchyBar shows your current and next event and today's events in the menu bar.</string>
</dict></plist>
EOF
  if swiftc -O -o "$tmp/app/Contents/MacOS/SketchybarCalendar" "$CAL_SRC" 2>"$tmp/err"; then
    codesign --force --sign - --identifier "$CAL_ID" "$tmp/app" 2>/dev/null
    pkill -x SketchybarCalendar 2>/dev/null
    rm -rf "$CAL_APP"
    mkdir -p "${CAL_APP%/*}"
    mv "$tmp/app" "$CAL_APP"
    rm -rf "$tmp"
  else
    cat "$tmp/err" >&2
    rm -rf "$tmp"
    return 1
  fi
}

cal_ensure() {
  if [ ! -x "$CAL_BIN" ] || [ "$CAL_SRC" -nt "$CAL_BIN" ]; then
    command -v swiftc >/dev/null || return 1  # needs Xcode's command line tools
    cal_build || return 1
  fi
  pgrep -x SketchybarCalendar >/dev/null || open -g -j "$CAL_APP"
}

cal_read() {
  CAL_STATE= CAL_KIND= CAL_START= CAL_END= CAL_COLOR= CAL_LINK= CAL_TITLE=
  [ -r "$CAL_FILE" ] || return 1
  if [ "$(cat "$CAL_FILE")" = denied ]; then CAL_STATE=denied; return 0; fi
  local kind start end color link title
  while IFS=$'\t' read -r kind start end color link title || [ -n "$kind" ]; do
    [ -z "$kind" ] && continue
    # The first line is shown: the event going on now, else the next one
    CAL_KIND=$kind CAL_START=$start CAL_END=$end CAL_COLOR=${color#-} CAL_LINK=${link#-} CAL_TITLE=$title
    break
  done < "$CAL_FILE"
  [ -n "$CAL_KIND" ] && CAL_STATE=ok
  [ -n "$CAL_STATE" ]
}

cal_when() {
  local now mins
  now=$(date +%s)
  if [ "$CAL_KIND" = now ]; then
    mins=$(( (CAL_END - now + 59) / 60 ))
    if (( mins <= 15 )); then echo "${mins} min left"; else echo "until $(date -r "$CAL_END" +%H:%M)"; fi
    return
  fi
  mins=$(( (CAL_START - now + 59) / 60 ))
  if (( mins <= 1 )); then echo "now"
  elif (( mins < 60 )); then echo "in ${mins} min"
  elif [ "$(date -r "$CAL_START" +%F)" = "$(date +%F)" ]; then date -r "$CAL_START" +%H:%M
  else date -r "$CAL_START" +'tomorrow %H:%M'
  fi
}

cal_open() {
  cal_read
  if [ "$CAL_STATE" = denied ]; then
    open "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars"
  elif [ -n "$CAL_LINK" ]; then
    open "$CAL_LINK"
  else
    open -a Calendar
  fi
}
