-- ~/.config/nvim/lua/plugins/obsidian.lua
-- Community-maintained obsidian.nvim (replaces the unmaintained epwalsh/obsidian.nvim)
return {
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*", -- latest release
    ft = "markdown",
    cmd = "Obsidian",
    ---@module 'obsidian'
    ---@type obsidian.config
    opts = {
      legacy_commands = false,
      workspaces = {
        -- iCloud vault: change "Obsidian Vault" if your vault folder has another name
        { name = "notes", path = "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/My Vault/" },
      },
      daily_notes = { folder = "Calendar" },
      -- Completion for [[links]] and #tags now comes from obsidian.nvim's built-in
      -- language server, so it works with LazyVim's blink.cmp automatically.
      completion = { min_chars = 2 },
      picker = { name = "snacks.picker" }, -- LazyVim's default picker
      -- render-markdown.nvim (LazyVim markdown extra) handles how notes look
      ui = { enabled = false },
    },
    keys = {
      { "<leader>oo", "<cmd>Obsidian quick_switch<cr>", desc = "Find note" },
      { "<leader>os", "<cmd>Obsidian search<cr>", desc = "Search vault" },
      { "<leader>ot", "<cmd>Obsidian today<cr>", desc = "Today's daily note" },
      { "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Backlinks" },
      { "<leader>og", "<cmd>Obsidian tags<cr>", desc = "Tags" },
      { "<leader>on", "<cmd>Obsidian new<cr>", desc = "New note" },
      {
        "<leader>od",
        function()
          require("util.dataview").run()
        end,
        ft = "markdown",
        desc = "Render Dataview block",
      },
    },
  },
}
