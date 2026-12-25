-- ~/.config/nvim/lua/plugins/colorscheme.lua
-- Canvas: a dark, brownish-beige paper theme. It is catppuccin.nvim with its
-- mocha palette swapped for the Canvas colours (lua/config/canvas_palette.lua,
-- generated from canvas/palette.json by canvas/build.py), so every plugin
-- integration catppuccin ships keeps working. Same slot names as AnuPpuccin.
--
-- Transparent background, so the terminal (and its Canvas background) shows
-- through. OneDark is still installed: `:colorscheme onedark` switches back.

local canvas = require("config.canvas_palette")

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

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true,
      term_colors = true,
      color_overrides = { mocha = canvas },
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
          LineNr = { fg = c.surface2 },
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
    -- LazyVim applies the colorscheme before lazy.nvim runs this plugin's
    -- setup, which left the stock mocha colours on screen. Set up, then load.
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  {
    "navarasu/onedark.nvim",
    lazy = true,
    opts = {
      style = "deep",
      transparent = true,
      term_colors = true,
      ending_tildes = false,
      code_style = { comments = "italic", keywords = "bold" },
      lualine = { transparent = true },
      diagnostics = { darker = true, undercurl = true, background = false },
    },
  },

  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "catppuccin" },
  },
}
