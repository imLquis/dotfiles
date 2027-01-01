-- ~/.config/nvim/lua/plugins/colorscheme.lua
-- OneDark is the default, on the wallpaper's paper (dark or light, with macOS):
-- wallpaper/sync.sh writes it, and open Neovims change along. Without that file it is plain OneDark. `:colorscheme catppuccin-macchiato` switches to the muted
-- theme: catppuccin.nvim with its palette swapped for lua/config/muted_palette.lua
-- (or config.canvas_palette for the stronger Canvas colours). Plain `catppuccin` is
-- the stock theme that Neovim itself ships.
--
-- Transparent background, so the terminal shows through.

local palette = require("config.muted_palette")

-- Highlight groups forced transparent after any colorscheme loads
local transparent_groups = {
  "Normal",
  "NormalNC",
  "NormalFloat",
  "FloatBorder",
  "FloatTitle",
  "SignColumn",
  "LineNr",
  "CursorLineNr",
  "NonText",
  "EndOfBuffer",
  "Folded",
  "Pmenu",
  "StatusLine",
  "StatusLineNC",
  "TabLineFill",
  "WinSeparator",
  "VertSplit",
  "MsgArea",
  "TelescopeNormal",
  "TelescopeBorder",
  "TelescopePromptNormal",
  "TelescopePromptBorder",
  "TelescopeResultsNormal",
  "TelescopePreviewNormal",
  "NeoTreeNormal",
  "NeoTreeNormalNC",
  "NeoTreeEndOfBuffer",
  "NeoTreeFloatBorder",
  "NeoTreeFloatTitle",
  "NvimTreeNormal",
  "NvimTreeEndOfBuffer",
  "BufferLineFill",
  "WhichKeyNormal",
  "WhichKeyBorder",
  "SnacksNormal",
  "SnacksPicker",
  "SnacksPickerBorder",
  "LazyNormal",
  "MasonNormal",
}

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("TransparentUI", { clear = true }),
  callback = function()
    for _, group in ipairs(transparent_groups) do
      local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
      hl.bg, hl.ctermbg = nil, nil
      vim.api.nvim_set_hl(0, group, hl)
    end
  end,
})

-- The wallpaper's paper in OneDark's slots: `dark` for background=dark and `light` for
-- background=light (this onedark then takes the style's light version, light_deep), and
-- `mode`, the appearance macOS shows now, which 'background' follows.
local wallpaper = vim.fn.expand("~/.cache/wallpaper/nvim.lua")
local function wallpaper_theme()
  local ok, w = pcall(dofile, wallpaper)
  if not ok or type(w) ~= "table" or not w.dark then return {}, nil end
  return { deep = w.dark, light_deep = w.light }, w.mode
end

local function use_wallpaper(opts)
  local theme, mode = wallpaper_theme()
  opts.theme_colors = theme
  if mode and vim.o.background ~= mode then vim.o.background = mode end
  return opts
end

-- Take new ones over while Neovim runs. Watches the folder, as the file gets replaced.
local function follow_wallpaper()
  local watcher = vim.uv.new_fs_event()
  if not watcher or not vim.uv.fs_stat(vim.fs.dirname(wallpaper)) then return end
  watcher:start(vim.fs.dirname(wallpaper), {}, function(_, name)
    if name ~= vim.fs.basename(wallpaper) then return end
    vim.schedule(function()
      require("onedark").setup(use_wallpaper({}))
      if vim.g.colors_name == "onedark" then vim.cmd.colorscheme("onedark") end
    end)
  end)
end

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = true,
    opts = {
      flavour = "macchiato",
      transparent_background = true,
      term_colors = true,
      color_overrides = { all = palette }, -- whatever the flavour
      styles = {
        comments = { "italic" }, -- like pencil notes in a margin
        keywords = { "italic" },
        conditionals = { "italic" },
      },
      custom_highlights = function(c)
        return {
          Comment = { fg = c.overlay2, style = { "italic" } },
          CursorLine = { bg = c.mantle },
          CursorLineNr = { fg = c.lavender, style = { "bold" } },
          LineNr = { fg = c.overlay0 },
          Visual = { bg = c.surface1 },
          FloatBorder = { fg = c.surface2 },
          FloatTitle = { fg = c.lavender },
          WinSeparator = { fg = c.surface1 },
          Search = { fg = c.crust, bg = c.yellow },
          IncSearch = { fg = c.crust, bg = c.peach },
          MatchParen = { fg = c.peach, bg = c.surface1, style = { "bold" } },
          -- headings in markdown / obsidian notes, AnuPpuccin-style rainbow
          ["@markup.heading.1.markdown"] = { fg = c.red, style = { "bold" } },
          ["@markup.heading.2.markdown"] = { fg = c.peach, style = { "bold" } },
          ["@markup.heading.3.markdown"] = { fg = c.lavender, style = { "bold" } },
          ["@markup.heading.4.markdown"] = { fg = c.green, style = { "bold" } },
          ["@markup.heading.5.markdown"] = { fg = c.sapphire, style = { "bold" } },
          ["@markup.heading.6.markdown"] = { fg = c.mauve, style = { "bold" } },
        }
      end,
    },
  },

  {
    "navarasu/onedark.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "deep",
      transparent = true,
      term_colors = true,
      ending_tildes = false,
      code_style = { comments = "italic", keywords = "bold" },
      lualine = { transparent = true },
      diagnostics = { darker = true, undercurl = true, background = false },
    },
    -- Set up before loading, so the options above apply from the first draw
    config = function(_, opts)
      use_wallpaper(opts)
      opts.highlights = { CursorLineNr = { fg = "$bg_blue" }, FloatTitle = { fg = "$bg_blue" } } -- the accent
      require("onedark").setup(opts)
      vim.cmd.colorscheme("onedark")
      follow_wallpaper()
    end,
  },

  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "onedark" },
  },
}
