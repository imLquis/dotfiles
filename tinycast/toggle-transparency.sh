#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Toggle Transparency
# @raycast.mode silent
# @raycast.packageName Dotfiles
# @raycast.icon 🪟
# @raycast.description Turns the wallpaper transparency on or off.

# Strength and size or blur stay as they were last set (see overlay.sh)
exec /bin/bash "$HOME/.config/.dotfiles/veil/veil.sh"
