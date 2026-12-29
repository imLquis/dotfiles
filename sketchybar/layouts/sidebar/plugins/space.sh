#!/bin/bash
# Redraws the current workspace's app icons (top) and the pager dots (centre).
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/icon_map_fn.sh"
SLOTS=8

FOCUSED="${FOCUSED_WORKSPACE:-$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)}"
ALL=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null); [ -z "$ALL" ] && ALL="1 2 3 4 5 6 7 8 9"
WINDOWS="$($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format "%{workspace}%{tab}%{app-name}" 2>/dev/null)"
FRONT="$([ "$SENDER" = "front_app_switched" ] && echo "$INFO" || $HOME/.config/sketchybar/plugins/wm.sh list-windows --focused --format '%{app-name}' 2>/dev/null)"

args=()
# Apps in the focused workspace, each once, in window order
i=0
while IFS= read -r app; do
  [ -z "$app" ] && continue
  i=$((i + 1)); [ $i -gt $SLOTS ] && break
  icon_map "$app"
  color=$GREY_3; [ "$app" = "$FRONT" ] && color=$WHITE
  args+=(--set "sb_app.$i" drawing=on icon="$icon_result" icon.color=$color
         click_script="open -a \"$app\"")
done < <(printf '%s\n' "$WINDOWS" | awk -F'\t' -v s="$FOCUSED" '$1 == s && !seen[$2]++ { print $2 }')
for ((j = i + 1; j <= SLOTS; j++)); do args+=(--set "sb_app.$j" drawing=off); done

# Pager
OCCUPIED=" $(printf '%s\n' "$WINDOWS" | cut -f1 | sort -u | tr '\n' ' ') "
for sid in $ALL; do
  if [ "$sid" = "$FOCUSED" ]; then args+=(--set "sb_dot.$sid" label="●" label.color=$WHITE)
  elif [[ "$OCCUPIED" == *" $sid "* ]]; then args+=(--set "sb_dot.$sid" label="◉" label.color=$GREY_3)
  else args+=(--set "sb_dot.$sid" label="○" label.color=$GREY_2); fi
done
sketchybar "${args[@]}"
