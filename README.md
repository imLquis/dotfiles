# dotfiles

My macOS desktop: tiling windows with **OmniWM**, the bar and panels of
[**islet**](https://github.com/imLquis/islet) (I had claude built this, because sketchybar did not enable the type of animations i was envisioning), a **JankyBorders**
outline around the focused window, and the config for the **Rex** terminal.

Everything takes its colours from the wallpaper, see [Colours](#colours). Bar and border also
switch between light and dark with macOS.

Another piece of software I really enjoy using is `Elegante` to change my wallpapers:
[Elegante](https://github.com/Tanishquasar/elegante)

## Contents

| Folder         | Content                                                                              |
| -------------- | ------------------------------------------------------------------------------------ |
| `omniwm/`      | OmniWM config: gaps, keys, and pop-up apps                                           |
| `islet/`       | islet settings: layout, font, own switches in the control center                     |
| `wallpaper/`   | Colours from the wallpaper, for all the apps below                                   |
| `grain/`       | Film grain over the whole screen                                                     |
| `veil/`        | Wallpaper shining through all windows                                                |
| `tinycast/`    | Scripts to switch grain and transparency                                             |
| `rex/init.lua` | Rex terminal key bindings (tmux-style, prefix `Ctrl-a`)                              |
| `fastfetch/`   | fastfetch: the wallpaper as pixel art, and system info in its colours                |
| `nvim/`        | Neovim config based on LazyVim, with obsidian.nvim for notes                         |
| `zed/`         | Zed keys, the same as in Neovim with LazyVim, and a list of all files                  |
| `basalt/`      | basalt, a TUI for Obsidian notes, set to edit them in Neovim                         |
| `aerospace/`   | Older setup: AeroSpace config, plus `main-stack.sh` for a main window + stack layout |
| `sketchybar/`  | Older setup: SketchyBar with 16 layouts and 22 colour themes                         |

## Install

1. Install the tools:

   ```bash
   brew install --cask omniwm
   brew install FelixKratz/formulae/borders erikjuhani/tap/basalt jq fastfetch btop fzf fd
   brew install --cask font-sketchybar-app-font font-blex-mono-nerd-font
   ```

2. Clone the repo and link the configs into `~/.config`:

   ```bash
   git clone https://github.com/imLquis/dotfiles.git ~/.config/.dotfiles
   mkdir -p ~/.config/omniwm ~/.config/rex ~/.config/zed
   ln -s ~/.config/.dotfiles/islet ~/.config/islet
   ln -s ~/.config/.dotfiles/nvim ~/.config/nvim
   ln -s ~/.config/.dotfiles/basalt ~/.config/basalt
   ln -s ~/.config/.dotfiles/zed/keymap.json ~/.config/zed/keymap.json
   ln -s ~/.config/.dotfiles/zed/tasks.json ~/.config/zed/tasks.json
   ln -s ~/.config/.dotfiles/fastfetch ~/.config/fastfetch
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

   OmniWM asks for Accessibility access on first start.

4. Let the colours follow the wallpaper, now and after every login. This also starts
   JankyBorders. Building it needs the Xcode command line tools.

   ```bash
   ~/.config/.dotfiles/wallpaper/wallpaper.sh on
   ```

5. Set the menu bar to hide automatically, so islet can take its place.

## Colours

`wallpaper/` notices a new wallpaper (or light/dark mode), works out the colours and hands each
app its file. Open windows change along. Dark mode is grey, after OneDark: the greys lightly
tinted with the wallpaper's hue, with muted, dimmed colours. Light mode is paper rather than
white, darker and easier on the eyes, with ink on it, in a muted tone of the wallpaper: warm
for red, brown and tan wallpapers, a greyed sage for green, grey-blue slate for teal and blue.

| App          | What it gets                              | To set up once                                                    |
| ------------ | ----------------------------------------- | ----------------------------------------------------------------- |
| islet        | `~/.config/islet/colors.json`             |                                                                   |
| JankyBorders | the border's colour                       |                                                                   |
| Neovim       | OneDark in the wallpaper's greys or paper |                                                                   |
| fastfetch    | the wallpaper as pixel art                |                                                                   |
| Rex          | `rex-wallpaper` and `rex-wallpaper-light` | turn on Remote Control; Color Scheme on Auto to follow light/dark |
| Zed          | the themes `Wallpaper` and `Wallpaper Light` | `"theme": {"mode": "system", "dark": "Wallpaper", "light": "Wallpaper Light"}` |
| btop         | the theme `wallpaper`                     | `color_theme = "wallpaper"` and `truecolor = true` in `btop.conf` |
| Obsidian     | the CSS snippet `wallpaper-colors`        | turn the snippet on; made for the AnuPpuccin theme (any flavour)  |
| Zen          | `chrome/zen-wallpaper.css` in the profile | use its `--canvas-*` colours in `userChrome.css`; follows light/dark |
| Vesktop      | the theme `Wallpaper`                     | turn it on in Settings > Vencord > Themes; follows light/dark     |
| Dark Reader  | web pages in Zen in the same colours      | the Sine mod `wallpaper-sync` (with `darkreader-sync.sys.mjs`)    |
| Zen's pages  | `about:` pages in them (`zen-pages.css`)  | the same Sine mod                                                 |

```bash
wallpaper/wallpaper.sh sync   # make the colours anew
wallpaper/wallpaper.sh off    # stop, also after login
```

To add an app, write its format in `wallpaper/themes.py` and its place in `wallpaper/sync.sh`.
What went wrong the last time is in `~/.cache/wallpaper/sync.log`.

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

A big struggle I had, on my german keyboard Layout with Window Managers:
They usually rely on `opt+<number>` to swap spaces.
In the german keyboard layout i need those keys for brackets and similar things, so I cant use that.

The fix:

Window Manager now use a Hyper Key (`Ctrl-Alt-Cmd`, written `ctrl-alt-cmd` in
their configs as its main modifier. I use Tinycast's Hyper Key on
Right Command with **Include Shift** off, so `Hyper-Shift` shortcuts still work. Keys are mapped by US key positions
(`key-mapping.preset = 'qwerty'`), so on other layouts some keys sit elsewhere:
on a German keyboard `;` is `Ö`.

| Keys                  | Action                                   |
| --------------------- | ---------------------------------------- |
| `Hyper-H/J/K/L`       | Focus left / down / up / right           |
| `Hyper-Shift-H/J/K/L` | Move the window left / down / up / right |
| `Hyper-1…9`           | Go to workspace 1–9                      |
| `Hyper-Shift-1…9`     | Move the window to workspace 1–9         |
| `Hyper-Tab`           | Previous workspace                       |
| `Hyper-Shift-Tab`     | Move the workspace to the next monitor   |
| `Hyper-/`             | Tiles layout, horizontal / vertical      |
| `Hyper-,`             | Accordion layout, horizontal / vertical  |
| `Hyper-F`             | Float / tile the window                  |
| `Hyper-Return`        | Zen mode: only this window, and back     |
| `Hyper--` / `Hyper-=` | Shrink / grow the window                 |

### Rex

Just the best terminal, i have used, its truly an amazing piece of software.
I especially love using ctrl-a like a leaderkey for moving around !

## Credits

- [OmniWM](https://omniwm.app), [AeroSpace](https://github.com/nikitabobko/AeroSpace),
  [SketchyBar](https://github.com/FelixKratz/SketchyBar) and [JankyBorders](https://github.com/FelixKratz/JankyBorders)
- App icons in the bar: [sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font)

## License

[MIT](LICENSE)
