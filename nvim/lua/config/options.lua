-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
--
-- Set Spell Languages to english and german
vim.opt.spelllang = { "de_de", "en_us" }

-- Scratchpad pop-up: :Send turns this buffer into a note in the vault (lua/scratchpad.lua)
require("scratchpad").setup()
