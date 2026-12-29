# dotfiles

My macOS desktop: tiling windows with **OmniWM**, the bar and panels of
[**islet**](https://github.com/imLquis/islet) (my own project, in Swift), a **JankyBorders**
outline around the focused window, and the config for the **Rex** terminal.

Bar and border follow the wallpaper, and switch between light and dark with macOS.

## Contents

| Folder         | Content                                                                              |
| -------------- | ------------------------------------------------------------------------------------ |
| `omniwm/`      | OmniWM config: gaps, keys, and pop-up apps                                           |
| `islet/`       | islet settings: layout, font, own switches in the control center                     |
| `grain/`       | Film grain over the whole screen                                                     |
| `veil/`        | Wallpaper shining through all windows                                                |
| `tinycast/`    | Scripts to switch grain and transparency                                             |
| `rex/init.lua` | Rex terminal key bindings (tmux-style, prefix `Ctrl-a`)                              |
| `nvim/`        | Neovim config based on LazyVim, with obsidian.nvim for notes                         |
| `aerospace/`   | Older setup: AeroSpace config, plus `main-stack.sh` for a main window + stack layout |
| `sketchybar/`  | Older setup: SketchyBar with 16 layouts and 22 colour themes                         |

## Install

1. Install the tools:

   ```bash
   brew install --cask omniwm
   brew install FelixKratz/formulae/borders jq
   brew install --cask font-sketchybar-app-font font-blex-mono-nerd-font
   ```

2. Clone the repo and link the configs into `~/.config`:

   ```bash
   git clone https://github.com/imLquis/dotfiles.git ~/.config/.dotfiles
   ln -s ~/.config/.dotfiles/islet ~/.config/islet
   ln -s ~/.config/.dotfiles/nvim ~/.config/nvim
   mkdir -p ~/.config/omniwm ~/.config/rex
   ln -s ~/.config/.dotfiles/omniwm/init.luau ~/.config/omniwm/init.luau
   ln -s ~/.config/.dotfiles/omniwm/settings.luau ~/.config/omniwm/settings.luau
   ln -s ~/.config/.dotfiles/rex/init.lua ~/.config/rex/init.lua
   ```

   Back up any existing configs with these names first. The monitors in
   `omniwm/settings.luau` are placeholders: copy `.env.example` to `.env`, fill in yours, and
   run `./env.sh setup`.

3. Build and start [islet](https://github.com/imLquis/islet); its README has the details:

   ```bash
   git clone https://github.com/imLquis/islet.git ~/islet
   ~/islet/scripts/build.sh
   open -a OmniWM
   open ~/islet/build/Islet.app
   ~/islet/build/Islet.app/Contents/MacOS/islet login on
   ```

   OmniWM asks for Accessibility access on first start. islet starts JankyBorders.

4. Set the menu bar to hide automatically, so islet can take its place.

## Switching the bar's look

In islet's control center, or:

```bash
alias islet=~/islet/build/Islet.app/Contents/MacOS/islet
islet layout next      # or: islands, capsule, full, frame
```

The window gaps change with the layout. islet writes the layout into `islet/config.json` and
the gaps into `omniwm/settings.luau`, so git shows both as changed after a switch.

## The older setup: AeroSpace and SketchyBar

Before OmniWM and islet I used AeroSpace with a SketchyBar in 16 layouts and 22 themes. I no
longer use it, and nothing above needs it, but both configs are still here to take. See
[`sketchybar/README.md`](sketchybar/README.md).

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

- [OmniWM](https://omniwm.app), [AeroSpace](https://github.com/nikitabobko/AeroSpace),
  [SketchyBar](https://github.com/FelixKratz/SketchyBar) and [JankyBorders](https://github.com/FelixKratz/JankyBorders)
- App icons in the bar: [sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font)

## License

[MIT](LICENSE)
