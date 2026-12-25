return {
  "Vigemus/iron.nvim",
  main = "iron.core",
  opts = function()
    return {
      config = {
        repl_definition = {
          python = vim.tbl_extend("force", require("iron.fts.python").ipython, {
            block_dividers = { "# %%", "#%%" },
          }),
        },
        repl_open_cmd = require("iron.view").split.vertical.botright(0.4),
      },
      keymaps = {
        toggle_repl = "<leader>rr",
        send_line = "<leader>rl",
        visual_send = "<leader>rs",
        send_code_block = "<leader>rc",
        send_code_block_and_move = "<leader>rn",
      },
    }
  end,
}
