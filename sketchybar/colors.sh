#!/bin/bash

# Shared values; each theme in themes/ sets the palette.
# Switch themes with theme.sh instead of editing this file.
export WHITE=0xffffffff
export BLACK=0xff050505
export TRANSPARENT=0x00000000
export FONT="DepartureMono Nerd Font"

# The active theme's name lives outside the repo, so switching keeps git clean.
THEME="$(cat "$HOME/.cache/sketchybar_theme" 2>/dev/null)"
THEME_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}/themes"
[ -f "$THEME_DIR/$THEME.sh" ] || THEME=auto
source "$THEME_DIR/$THEME.sh"

# Palette accents: themes without their own fall back to the theme's text colours
: "${ACC_RED:=$WHITE}" "${ACC_GREEN:=$GREY_4}" "${ACC_YELLOW:=$GREY_4}" "${ACC_BLUE:=$GREY_4}"
: "${ACC_MAGENTA:=$GREY_4}" "${ACC_CYAN:=$GREY_4}" "${ACC_ORANGE:=$GREY_4}"
export ACC_RED ACC_GREEN ACC_YELLOW ACC_BLUE ACC_MAGENTA ACC_CYAN ACC_ORANGE

# glass_alpha <hex>: a translucent layout's glass opacity. The "auto" theme sets
# GLASS_ALPHA to what the wallpaper needs for readable text; never go below the
# layout's own value.
glass_alpha() {
  local own=$1 need=${GLASS_ALPHA:-00}
  if (( 16#$need > 16#$own )); then echo "$need"; else echo "$own"; fi
}
