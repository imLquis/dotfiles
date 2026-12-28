# dotfiles

My macOS desktop: tiling windows with **AeroSpace**, a **SketchyBar** status bar with
16 layouts and 22 colour themes, a **JankyBorders** outline around the focused window,
and the config for the **Rex** terminal.

The bar and border can follow your wallpaper: the `auto` theme picks its colours from
the current wallpaper and switches between light and dark with macOS.

## Contents

| Folder                          | Content                                                                       |
| ------------------------------- | ----------------------------------------------------------------------------- |
| `aerospace/`                    | AeroSpace config, plus `main-stack.sh` for a main window + stack layout       |
| `sketchybar/`                   | The bar: `layouts/` (bar designs), `themes/` (colours), `theme.sh` (switcher) |
| `sketchybar/plugins/borders.sh` | Starts JankyBorders in the theme's accent colour                              |
| `rex/init.lua`                  | Rex terminal key bindings (tmux-style, prefix `Ctrl-a`)                       |
| `nvim/`                         | Neovim config based on LazyVim, with obsidian.nvim for notes                  |

## Install

1. Install the tools:

   ```bash
   brew install --cask nikitabobko/tap/aerospace
   brew tap FelixKratz/formulae
   brew install sketchybar borders jq fzf switchaudio-osx
   brew install --cask font-sketchybar-app-font font-sf-pro font-departure-mono-nerd-font
   ```

   `jq` is used by several bar items, `fzf` only by the interactive theme picker.
   The `auto` theme also needs `python3` (the one that comes with Xcode's command line
   tools is enough).

2. Clone the repo and link the folders into `~/.config`:

   ```bash
   git clone https://github.com/imLquis/dotfiles.git ~/.config/.dotfiles
   ln -s ~/.config/.dotfiles/aerospace ~/.config/aerospace
   ln -s ~/.config/.dotfiles/sketchybar ~/.config/sketchybar
   ln -s ~/.config/.dotfiles/nvim ~/.config/nvim
   mkdir -p ~/.config/rex && ln -s ~/.config/.dotfiles/rex/init.lua ~/.config/rex/init.lua
   ```

   Back up any existing `~/.config/aerospace`, `~/.config/sketchybar` or `~/.config/nvim` first.

3. Start everything:

   ```bash
   brew services start sketchybar
   open -a AeroSpace
   ```

   AeroSpace asks for Accessibility access on first start. JankyBorders is started by
   the bar, so it needs nothing else.

4. Recommended macOS settings for AeroSpace: turn off **Displays have separate Spaces**
   (System Settings → Desktop & Dock), and set the menu bar to hide automatically so
   SketchyBar can take its place.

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

I use the folling aliases:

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

### Low Power Mode from the bar (islands)

Click the battery: the leaf turns Low Power Mode on, the bolt turns it off, for the power
source in use. macOS asks for an admin password each time. To skip that, allow only these
four commands without one:

```bash
echo "$USER ALL=(root) NOPASSWD: /usr/bin/pmset -b lowpowermode 0, /usr/bin/pmset -b lowpowermode 1, /usr/bin/pmset -c lowpowermode 0, /usr/bin/pmset -c lowpowermode 1" | sudo tee /etc/sudoers.d/sketchybar-lowpower >/dev/null && sudo chmod 440 /etc/sudoers.d/sketchybar-lowpower && sudo visudo -c
```

Undo it with `sudo rm /etc/sudoers.d/sketchybar-lowpower`.

## Keys

A big struggle I had, on my german keyboard Layout with aersopace:

AeroSpace uses a Hyper Key (`Ctrl-Alt-Cmd`, written `ctrl-alt-cmd` in
`aerospace.toml`) as its main modifier. I use Tinycast's Hyper Key on
Right Command with **Include Shift** off, so `Hyper-Shift` shortcuts still work. Keys are mapped by US key positions
(`key-mapping.preset = 'qwerty'`), so on other layouts some keys sit elsewhere:
on a German keyboard `;` is `Ö`.

| Keys                        | Action                                   |
| --------------------------- | ---------------------------------------- |
| `Hyper-H/J/K/L`          | Focus left / down / up / right           |
| `Alt-Shift-H/J/K/L`         | Move the window left / down / up / right |
| `Hyper-1…9`              | Go to workspace 1–9                      |
| `Hyper-Shift-1…9`        | Move the window to workspace 1–9         |
| `Hyper-Tab`              | Previous workspace                       |
| `Hyper-Shift-Tab`        | Move the workspace to the next monitor   |
| `Hyper-/`                | Tiles layout, horizontal / vertical      |
| `Hyper-,`                | Accordion layout, horizontal / vertical  |
| `Hyper-F`                | Float / tile the window                  |
| `Hyper--` / `Hyper-=` | Shrink / grow the window                 |
| `Hyper-M`                | Main window width 2/3 ↔ 1/2              |
| `Hyper-Shift-M`          | Main + stack layout on / off             |
| `Hyper-Shift-;`          | Service mode (below)                     |

### Main + stack

`aerospace/main-stack.sh` gives every workspace a main window on the left (2/3 of the
width) with the other windows stacked on the right. `Hyper-M` switches the main
window between 2/3 and 1/2 for the current workspace; `Hyper-Shift-M` turns the
whole thing off for AeroSpace's normal even tiling. Gaps are 20 px everywhere; change
`side=` in `sketchybar/layouts/default.gaps` and the `gaps.*` lines in
`aerospace.toml` together.

### Rex

Just the best terminal, i have used, its truly an amazing piece of software.

## Credits

- [AeroSpace](https://github.com/nikitabobko/AeroSpace),
  [SketchyBar](https://github.com/FelixKratz/SketchyBar) and
  [JankyBorders](https://github.com/FelixKratz/JankyBorders)
- App icons in the bar: [sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font)

## License

[MIT](LICENSE)
