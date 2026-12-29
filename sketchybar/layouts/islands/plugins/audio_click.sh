#!/bin/bash
# audio_click.sh <volume|mic> [mute]: click handler for both items.
# Left-click toggles the item's pop-up; right-click, or "mute", mutes or unmutes.
# The device list needs SwitchAudioSource (brew install switchaudio-osx).
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/layouts/islands/plugins/popup.sh"
ITEM=$1
case "$ITEM" in
  volume) TYPE=output ISLAND=audio_island ;;
  mic)    TYPE=input ISLAND=mic_island ;;
  *) echo "usage: audio_click.sh <volume|mic> [mute]" >&2; exit 1 ;;
esac
MIC_LEVEL="$HOME/.cache/sketchybar_mic_level" # input volume to restore on unmute

toggle_mute() {
  if [ "$ITEM" = volume ]; then
    osascript -e 'set volume output muted (not (output muted of (get volume settings)))'
    return
  fi
  local level
  level="$(osascript -e 'input volume of (get volume settings)')"
  case "$level" in
    0)
      level="$(cat "$MIC_LEVEL" 2>/dev/null)"
      osascript -e "set volume input volume ${level:-100}" ;;
    [1-9]*)
      echo "$level" > "$MIC_LEVEL"
      osascript -e 'set volume input volume 0' ;;
  esac
  "$CONFIG_DIR/layouts/islands/plugins/mic.sh"
}

# add_row <n> <text> <color> <click script>
add_row() {
  args+=(--add item "$ITEM.device.$1" "popup.$ISLAND"
         --set "$ITEM.device.$1" icon.drawing=off
               label="$2" label.color="$3" label.font="$FONT_LABEL"
               label.width=204 label.max_chars=28
               label.padding_left=12 label.padding_right=12
               click_script="$4")
}

open_popup() {
  local close="sketchybar --set $ISLAND popup.drawing=off" current device color n=0
  # The volume label has the chosen font (theme.sh font), so rows match it
  FONT_LABEL="$(query volume .label.font)"
  args=()
  if [ "$ITEM" = mic ]; then
    local mute="$CONFIG_DIR/layouts/islands/plugins/audio_click.sh mic mute"
    case "$(osascript -e 'input volume of (get volume settings)')" in
      0)      add_row mute "􀊱  Turn mic on" "$ACC_RED" "$mute" ;;
      [1-9]*) add_row mute "􀊳  Turn mic off" "$GREY_4" "$mute" ;;
      *)      add_row mute "This mic can't be muted" "$GREY_3" "$close" ;;
    esac
  fi
  if command -v SwitchAudioSource >/dev/null; then
    current="$(SwitchAudioSource -t $TYPE -c)"
    while IFS= read -r device; do
      [ -n "$device" ] || continue
      color=$GREY_3
      [ "$device" = "$current" ] && color=$WHITE
      add_row $n "$device" "$color" \
        "SwitchAudioSource -t $TYPE -s $(printf %q "$device"); $close"
      n=$((n + 1))
    done < <(SwitchAudioSource -a -t $TYPE)
  elif [ "$ITEM" = mic ]; then
    add_row 0 "Needs switchaudio-osx" "$GREY_3" "$close" # else the pop-up would be empty
  fi
  sketchybar --remove "/$ITEM\.device\..*/" >/dev/null 2>&1
  [ "${#args[@]}" -gt 0 ] && sketchybar "${args[@]}"
  show_popup "$ISLAND"
}

if [ "$BUTTON" = right ] || [ "$2" = mute ]; then
  close_popups
  toggle_mute
elif [ "$(query "$ISLAND" .popup.drawing)" = on ]; then
  sketchybar --set "$ISLAND" popup.drawing=off
else
  open_popup
fi
