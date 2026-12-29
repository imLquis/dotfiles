# SketchyBar

My older bar, with 16 layouts and 22 colour themes. I use
[islet](https://github.com/imLquis/islet) now, so this is no longer developed, but it is
yours to take. The `auto` theme picks its colours from the wallpaper and switches
between light and dark with macOS.

It goes with the AeroSpace config in [`../aerospace`](../aerospace), which tells it about
workspace changes.

## Install

```bash
brew install --cask nikitabobko/tap/aerospace
brew install FelixKratz/formulae/sketchybar FelixKratz/formulae/borders jq fzf switchaudio-osx
brew install --cask font-sketchybar-app-font font-sf-pro font-departure-mono-nerd-font
git clone https://github.com/imLquis/dotfiles.git ~/.config/.dotfiles
ln -s ~/.config/.dotfiles/aerospace ~/.config/aerospace
ln -s ~/.config/.dotfiles/sketchybar ~/.config/sketchybar
brew services start sketchybar
open -a AeroSpace
```

Back up any existing `~/.config/aerospace` or `~/.config/sketchybar` first. AeroSpace asks for
Accessibility access on first start. The bar starts JankyBorders in the theme's accent colour.
The `auto` theme needs `python3`, which comes with Xcode's command line tools.

In the macOS settings, turn off **Displays have separate Spaces** (Desktop & Dock) and set the
menu bar to hide automatically.

## Switching the bar's look

```bash
~/.config/sketchybar/theme.sh                    # pick a colour theme (fzf)
~/.config/sketchybar/theme.sh <name> | next      # switch theme
~/.config/sketchybar/theme.sh layout             # pick a layout (fzf)
~/.config/sketchybar/theme.sh layout <name>      # switch layout
~/.config/sketchybar/theme.sh position <auto|top|bottom|left|right>
~/.config/sketchybar/theme.sh font               # pick the text font (fzf, all installed fonts)
~/.config/sketchybar/theme.sh font <family>      # e.g. "SF Pro Rounded"; layout = the layout's own
~/.config/sketchybar/theme.sh font next | list   # cycle a short list (FONT_CYCLE in plugins/font.sh)
```

The font switch changes every text label in any layout and keeps its weight and size; a
font without that weight gets its closest one. Icons keep their own fonts.

I used these aliases:

```bash
alias sbt='~/.config/sketchybar/theme.sh'
alias sbl='~/.config/sketchybar/theme.sh layout'
alias sbp='~/.config/sketchybar/theme.sh position'
alias sbf='~/.config/sketchybar/theme.sh font'
```

**Layouts:** bento, capsule, glass, horns, hud, i3bar, islands, monitor, pebble, pixel,
polybar, sidebar, statusline, taskbar, waybar, zen.

**Themes:** auto (follows the wallpaper), amber, blue, catppuccin, dimmed,
dragon, everforest, gray, green, gruvbox, i3, nord, onedark, orange, phosphor,
purple, red, rosepine, teal, tokyonight, yellow, zenwritten.

Your choices are saved in `~/.cache`, not in the repo. When the bar moves, AeroSpace's
window gaps move with it.

## Low Power Mode from the bar

In the `islands` layout, click the battery: the leaf turns Low Power Mode on, the bolt turns it off, for the power
source in use. macOS asks for an admin password each time. To skip that, allow only these
four commands without one:

```bash
echo "$USER ALL=(root) NOPASSWD: /usr/bin/pmset -b lowpowermode 0, /usr/bin/pmset -b lowpowermode 1, /usr/bin/pmset -c lowpowermode 0, /usr/bin/pmset -c lowpowermode 1" | sudo tee /etc/sudoers.d/sketchybar-lowpower >/dev/null && sudo chmod 440 /etc/sudoers.d/sketchybar-lowpower && sudo visudo -c
```

Undo it with `sudo rm /etc/sudoers.d/sketchybar-lowpower`.
