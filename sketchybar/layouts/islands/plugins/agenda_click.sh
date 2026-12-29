#!/bin/bash
# Click handler for the agenda island. Left-click toggles the list of today's
# events; right-click joins the shown event's call, else opens Calendar.
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/layouts/islands/plugins/popup.sh"
source "$CONFIG_DIR/plugins/calendar.sh"
CLOSE="sketchybar --set agenda_island popup.drawing=off"

# add_row <n> <text> <text color> <dot color> <click script>
add_row() {
  args+=(--add item "agenda.today.$1" popup.agenda_island
         --set "agenda.today.$1" icon=● icon.font="SF Pro:Regular:9.0" icon.color="$4"
               icon.padding_left=12 icon.padding_right=4
               label="$2" label.color="$3" label.font="$FONT_LABEL"
               label.width=310 label.max_chars=40
               click_script="$5")
}

open_popup() {
  local now midnight kind start end color link title when text n=0
  now=$(date +%s)
  midnight=$(date -j -f '%F %T' "$(date +%F) 00:00:00" +%s)
  # The island's label has the chosen font (theme.sh font), so rows match it
  FONT_LABEL="$(query agenda.when .label.font)"
  args=()

  cal_read
  if [ "$CAL_STATE" = denied ]; then
    add_row 0 "Allow access in System Settings" "$GREY_4" "$GREY_3" \
      "open 'x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars'; $CLOSE"
    n=1
  elif [ -r "$CAL_TODAY" ]; then
    while IFS=$'\t' read -r kind start end color link title || [ -n "$kind" ]; do
      [ -n "$kind" ] || continue
      if [ "$kind" = allday ]; then when="All day"
      elif (( start < midnight )); then when="until $(date -r "$end" +%H:%M)"
      else when="$(date -r "$start" +%H:%M)"
      fi
      color=${color#-}; color=${color:-$GREY_4}; text=$GREY_4
      if [ "$kind" != allday ]; then
        if (( end <= now )); then text=$GREY_3 color=$GREY_2      # over
        elif (( start <= now )); then text=$WHITE                 # going on
        fi
      fi
      # Titles and links come from invitations, so the link is shell-quoted
      case "$link" in
        http://*|https://*) link="open $(printf %q "$link")" ;;
        *) link="open -a Calendar" ;;
      esac
      add_row $n "$when  $title" "$text" "$color" "$link; $CLOSE"
      n=$((n + 1))
    done < "$CAL_TODAY"
  fi
  [ $n -gt 0 ] || add_row 0 "No events today" "$GREY_3" "$GREY_2" "open -a Calendar; $CLOSE"

  sketchybar --remove '/agenda\.today\..*/' >/dev/null 2>&1
  sketchybar "${args[@]}"
  show_popup agenda_island
}

if [ "$BUTTON" = right ]; then
  $CLOSE
  cal_open
elif [ "$(query agenda_island .popup.drawing)" = on ]; then
  $CLOSE
else
  open_popup
fi
