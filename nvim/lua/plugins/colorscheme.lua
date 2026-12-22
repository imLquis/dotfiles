-- ~/.config/nvim/lua/plugins/colorscheme.lua
-- OneDark (navarasu/onedark.nvim) with a transparent background.
--
-- Styles: "dark" (classic Atom OneDark), "darker" (closest to JetBrains),
-- "cool", "deep", "warm", "warmer". Cycle live with <leader>ts.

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

local function make_transparent()
  for _, group in ipairs(transparent_groups) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    hl.bg, hl.ctermbg = nil, nil
    vim.api.nvim_set_hl(0, group, hl)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("TransparentUI", { clear = true }),
  callback = make_transparent,
})

return {
  {
    "navarasu/onedark.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "deep",
      transparent = true,
      term_colors = true,
      ending_tildes = false,
      toggle_style_key = "<leader>ts",
      code_style = {
        comments = "italic",
        keywords = "bold",
        functions = "none",
        strings = "none",
        variables = "none",
      },
      lualine = { transparent = true },
      diagnostics = { darker = true, undercurl = true, background = false },
    },
    config = function(_, opts)
      require("onedark").setup(opts)
    end,
  },

  -- Tell LazyVim to use it (otherwise it falls back to tokyonight)
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "onedark" },
  },
}
