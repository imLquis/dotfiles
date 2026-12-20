#!/bin/bash
# Auto: colours pulled from the current wallpaper by plugins/wallsync.sh
# (WallpaperMachine or the macOS desktop picture). Updates by itself when the
# wallpaper changes or macOS switches between light and dark.
if [ -f "$HOME/.cache/sketchybar/wallpaper_colors.sh" ]; then
  source "$HOME/.cache/sketchybar/wallpaper_colors.sh"
else
  # Until the first sync: near-black glass with soft grey text
  export BAR_COLOR=0x4D0A0A0A
  export ITEM_BG_COLOR=0x30A1A1A1
  export ACCENT_COLOR=0x81A1A1A1
  export BAR_BORDER_COLOR=0x26a1a1a1
  export BRACKET_BORDER_COLOR=0x1fa1a1a1
  export GREY_1=0xff303030   # separators, empty dots
  export GREY_2=0xff4e4e4e   # inactive workspace icons
  export GREY_3=0xff747474   # secondary text
  export GREY_4=0xffc2c2c2   # primary text
  export WHITE=0xffafafaf    # highlight: focused workspace, clock, low battery
fi
