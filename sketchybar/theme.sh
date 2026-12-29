#!/bin/bash
# Switch SketchyBar themes (colours) and layouts (bar design).
#   theme.sh                 fuzzy-pick a theme (needs fzf)
#   theme.sh <name>          switch to a theme
#   theme.sh next            next theme
#   theme.sh list            list themes, current one marked
#   theme.sh layout          fuzzy-pick a layout
#   theme.sh layout <name>   switch layout (keeps the current theme; the layout's
#                            default_theme is used only if no theme is set yet)
#   theme.sh layout next     next layout (toggles pixel <-> glass)
#   theme.sh layout list     list layouts
#   theme.sh position        fuzzy-pick where the bar sits
#   theme.sh position <auto|top|bottom|left|right|next|list>
#                            auto = wherever the layout puts it (default_position
#                            file; top if none). Horizontal layouts take top/bottom,
#                            the sidebar takes left/right.
#   theme.sh font            fuzzy-pick the text font from all installed fonts
#   theme.sh font <family>   use that font for all text, e.g. "SF Pro Rounded"
#   theme.sh font layout     back to each layout's own fonts
#   theme.sh font next       next font from a short list (FONT_CYCLE in plugins/font.sh)
#   theme.sh font list       that short list, current one marked
#                            Labels keep their weight and size; icons keep their fonts.
# Choices live in ~/.cache, outside the repo, so switching keeps git clean.
# AeroSpace's outer gaps follow the bar: on every layout or position switch the
# four gaps.outer lines are rewritten (through the symlink) and AeroSpace is
# reloaded. With a top bar the committed values (layouts/default.gaps) return,
# so git stays clean. OmniWM's gaps (omniwm/settings.luau) follow the same way.

SB="$HOME/.config/sketchybar"
CACHE="$HOME/.cache"

# pick <kind> <dir> <pattern> <current> <arg>  -> prints the chosen name
pick() {
  local kind=$1 dir=$2 cur=$3 arg=$4 list i
  if [ "$kind" = theme ]; then
    list=($(ls "$dir" | sed -n 's/\.sh$//p'))
  elif [ "$kind" = position ]; then
    list=(auto $(valid_positions "$LAYOUT_NOW"))
  else
    list=($(cd "$dir" && for d in */; do [ -f "$d/bar.sh" ] && echo "${d%/}"; done))
  fi
  case "$arg" in
    "")
      command -v fzf >/dev/null || { echo "fzf not installed: brew install fzf" >&2; return 1; }
      printf '%s\n' "${list[@]}" | fzf --prompt="$kind ($cur)> " ;;
    next)
      local name="${list[0]}"
      for i in "${!list[@]}"; do
        [ "${list[$i]}" = "$cur" ] && name="${list[$(( (i + 1) % ${#list[@]} ))]}"
      done
      echo "$name" ;;
    list)
      for i in "${list[@]}"; do [ "$i" = "$cur" ] && echo "* $i" >&2 || echo "  $i" >&2; done
      return 1 ;;
    *) echo "$arg" ;;
  esac
}

# native_position <layout>: where the layout puts its bar (default_position file)
native_position() { cat "$SB/layouts/$1/default_position" 2>/dev/null || echo top; }
# valid_positions <layout>: vertical layouts move left/right, the rest top/bottom
valid_positions() {
  case "$(native_position "$1")" in left|right) echo "left right" ;; *) echo "top bottom" ;; esac
}
# effective_position <layout> <stored>: the stored choice if it suits the layout, else its native one
effective_position() {
  case " $(valid_positions "$1") " in *" $2 "*) echo "$2" ;; *) native_position "$1" ;; esac
}

# bar_prop <layout> <property>: first numeric value of e.g. height= in bar.sh
bar_prop() { sed -n "s/^ *$2=\([0-9]*\).*/\1/p" "$SB/layouts/$1/bar.sh" | head -1; }

# omniwm_gaps <position> <bottom> <left> <right> <side>: the same for OmniWM, which
# reloads by itself. Its top gap counts from the screen edge, 38 pt above the usable
# area on a notched display.
omniwm_gaps() {
  local conf="$HOME/.config/omniwm/settings.luau" top=$(( $5 + 38 )) tmp
  [ -e "$conf" ] || return 0
  [ "$1" = top ] && top=48
  tmp=$(mktemp)
  sed -E -e "s/^( *top = )[0-9.]+(, -- theme\.sh)/\1$top\2/" \
         -e "s/^( *bottom = )[0-9.]+(, -- theme\.sh)/\1$2\2/" \
         -e "s/^( *left = )[0-9.]+(, -- theme\.sh)/\1$3\2/" \
         -e "s/^( *right = )[0-9.]+(, -- theme\.sh)/\1$4\2/" "$conf" > "$tmp"
  cmp -s "$tmp" "$conf" || cat "$tmp" > "$conf"   # write through the symlink
  rm -f "$tmp"
}

# apply_gaps <layout> <stored position>: set AeroSpace's outer gaps to fit the bar
apply_gaps() {
  local layout=$1 pos f conf="" c top bottom left right s h y m tmp
  pos=$(effective_position "$layout" "$2")
  f="$SB/layouts/default.gaps"
  top=$(sed -n 's/^top=//p' "$f"); bottom=$(sed -n 's/^bottom=//p' "$f")
  s=$(sed -n 's/^side=//p' "$f"); s=${s:-10}       # gap at edges without a bar
  left=$s; right=$s
  h=$(bar_prop "$layout" height); h=${h:-32}
  y=$(bar_prop "$layout" y_offset); y=${y:-0}
  m=$(bar_prop "$layout" margin); m=${m:-0}
  case "$pos" in
    bottom) top=$s; bottom=$(( h + y + 6 )) ;;
    left)   top=$s; bottom=$s; left=$(( h + m + 6 )) ;;
    right)  top=$s; bottom=$s; right=$(( h + m + 6 )) ;;
  esac
  omniwm_gaps "$pos" "$bottom" "$left" "$right" "$s"
  for c in "$HOME/.aerospace.toml" "$HOME/.config/aerospace/aerospace.toml"; do
    [ -e "$c" ] && { conf="$c"; break; }
  done
  [ -n "$conf" ] || return 0
  tmp=$(mktemp)
  awk -v t="$top" -v b="$bottom" -v l="$left" -v r="$right" '
    /^gaps\.outer\.top *=/    { print "gaps.outer.top =        " t; next }
    /^gaps\.outer\.bottom *=/ { print "gaps.outer.bottom =     " b; next }
    /^gaps\.outer\.left *=/   { print "gaps.outer.left =       " l; next }
    /^gaps\.outer\.right *=/  { print "gaps.outer.right =      " r; next }
    { print }' "$conf" > "$tmp"
  if ! cmp -s "$tmp" "$conf"; then
    cat "$tmp" > "$conf"            # write through the symlink, keep it a link
    command -v aerospace >/dev/null && aerospace reload-config
  fi
  rm -f "$tmp"
}

mkdir -p "$CACHE"
LAYOUT_NOW="$(cat "$CACHE/sketchybar_layout" 2>/dev/null || echo pixel)"
POS_NOW="$(cat "$CACHE/sketchybar_position" 2>/dev/null || echo auto)"

if [ "$1" = font ]; then
  source "$SB/plugins/font.sh"
  cur="$(cat "$FONT_FILE" 2>/dev/null)"; cur="${cur:-layout}"
  case "$2" in
    "")
      command -v fzf >/dev/null || { echo "fzf not installed: brew install fzf" >&2; exit 1; }
      name="$({ echo layout; font_families; } | fzf --prompt="font ($cur)> ")" || exit 0 ;;
    next|list)
      list=(layout)
      while IFS= read -r f; do list+=("$f"); done < <(font_cycle)
      if [ "$2" = list ]; then
        for f in "${list[@]}"; do [ "$f" = "$cur" ] && echo "* $f" || echo "  $f"; done
        exit 0
      fi
      name="${list[0]}"
      for i in "${!list[@]}"; do
        [ "${list[$i]}" = "$cur" ] && name="${list[$(( (i + 1) % ${#list[@]} ))]}"
      done ;;
    *) name="$2" ;;
  esac
  if [ "$name" != layout ] && ! font_families | grep -qxF "$name"; then
    echo "no font: $name (try: theme.sh font, to pick from the installed ones)"; exit 1
  fi
  echo "$name" > "$FONT_FILE"
  echo "font: $name"
  sketchybar --reload
  exit 0
elif [ "$1" = position ]; then
  name=$(pick position "" "$POS_NOW" "$2") || exit 0
  case " auto $(valid_positions "$LAYOUT_NOW") " in
    *" $name "*) ;;
    *) echo "no position: $name for layout $LAYOUT_NOW (try: auto $(valid_positions "$LAYOUT_NOW"); left/right only for the sidebar layout)"; exit 1 ;;
  esac
  echo "$name" > "$CACHE/sketchybar_position"
  apply_gaps "$LAYOUT_NOW" "$name"
  echo "position: $name"
elif [ "$1" = layout ]; then
  cur="$(cat "$CACHE/sketchybar_layout" 2>/dev/null || echo pixel)"
  name=$(pick layout "$SB/layouts" "$cur" "$2") || exit 0
  [ -f "$SB/layouts/$name/bar.sh" ] || { echo "no layout: $name (try: theme.sh layout list)"; exit 1; }
  echo "$name" > "$CACHE/sketchybar_layout"
  apply_gaps "$name" "$POS_NOW"
  # Keep the current theme; fall back to the layout's default only on first use
  [ -s "$CACHE/sketchybar_theme" ] || { [ -f "$SB/layouts/$name/default_theme" ] && cp "$SB/layouts/$name/default_theme" "$CACHE/sketchybar_theme"; }
  echo "layout: $name, theme: $(cat "$CACHE/sketchybar_theme" 2>/dev/null || echo auto)"
else
  cur="$(cat "$CACHE/sketchybar_theme" 2>/dev/null || echo auto)"
  name=$(pick theme "$SB/themes" "$cur" "$1") || exit 0
  [ -f "$SB/themes/$name.sh" ] || { echo "no theme: $name (try: theme.sh list)"; exit 1; }
  echo "$name" > "$CACHE/sketchybar_theme"
  echo "theme: $name"
fi
# The "auto" palette depends on where the bar sits (it measures the wallpaper behind
# it), so refresh it after any switch; wallsync.sh reloads the bar itself.
if [ "$(cat "$CACHE/sketchybar_theme" 2>/dev/null)" = auto ]; then
  CONFIG_DIR="$SB" /bin/bash "$SB/plugins/wallsync.sh" sync >/dev/null && exit 0
fi
sketchybar --reload
