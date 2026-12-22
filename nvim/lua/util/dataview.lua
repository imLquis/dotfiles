-- ~/.config/nvim/lua/util/dataview.lua
-- Runs the ```dataview block under the cursor through the real Dataview plugin
-- (via the official Obsidian CLI) and shows the result in a floating window.
-- Needs: Obsidian 1.12.7+ running, its CLI enabled, and the Dataview plugin on.
local M = {}

-- iCloud vault: change "Obsidian Vault" if your vault folder has another name
local vault_path = vim.fn.expand("~/Library/Mobile Documents/iCloud~md~obsidian/Documents/My Vault")
vault_path = vault_path:gsub("/+$", "") -- a trailing slash would break the vault name
local vault_name = vim.fn.fnamemodify(vault_path, ":t") -- Obsidian's vault name = folder name
local result_rel = ".dataview-nvim.md" -- dotfile: Obsidian doesn't index it
local result_abs = vault_path .. "/" .. result_rel

-- Find the ```dataview block the cursor is in (or on).
local function block_under_cursor()
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local start
  for i = row, 1, -1 do
    if lines[i]:match("^%s*```%s*dataview%s*$") then
      start = i
      break
    end
    if i < row and lines[i]:match("^%s*```") then return nil end
  end
  if not start then return nil end
  for j = start + 1, #lines do
    if lines[j]:match("^%s*```%s*$") then
      if row > j then return nil end
      return table.concat(vim.list_slice(lines, start + 1, j - 1), "\n")
    end
  end
end

local function show(text)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, "\n"))
  vim.bo[buf].filetype = "markdown"
  vim.bo[buf].modifiable = false
  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor(vim.o.lines * 0.7)
  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    border = "rounded",
    title = " Dataview ",
    title_pos = "center",
  })
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, nowait = true })
end

function M.run()
  local query = block_under_cursor()
  if not query then
    return vim.notify("No ```dataview block under the cursor", vim.log.levels.WARN)
  end

  local file = vim.api.nvim_buf_get_name(0)
  local origin = file:sub(1, #vault_path) == vault_path and file:sub(#vault_path + 2) or ""

  -- The query runs inside Obsidian; the result is written to a hidden file in the
  -- vault, so this works whether or not the CLI waits for async code.
  local js = string.format(
    [[(async () => {
      let out;
      try {
        const dv = app.plugins.plugins.dataview?.api;
        if (!dv) throw "Dataview plugin is not enabled in this vault";
        const r = await dv.queryMarkdown(%s, %s);
        out = r.successful ? r.value : "Dataview error:\n" + r.error;
      } catch (e) { out = "Error: " + e; }
      await app.vault.adapter.write(%s, out);
    })(); "started"]],
    vim.json.encode(query),
    vim.json.encode(origin),
    vim.json.encode(result_rel)
  )

  os.remove(result_abs)
  vim.system({ "obsidian", "vault=" .. vault_name, "eval", "code=" .. js }, { text = true }, function(res)
    if res.code ~= 0 then
      vim.schedule(function()
        vim.notify("obsidian CLI failed. Is Obsidian running with the CLI enabled?\n" .. (res.stderr or ""), vim.log.levels.ERROR)
      end)
      return
    end
    -- Wait up to 5 s for Obsidian to write the result.
    local tries = 0
    local timer = vim.uv.new_timer()
    timer:start(100, 100, vim.schedule_wrap(function()
      tries = tries + 1
      local f = io.open(result_abs, "r")
      if f then
        local text = f:read("*a")
        f:close()
        timer:stop()
        timer:close()
        os.remove(result_abs)
        show(text ~= "" and text or "(no results)")
      elseif tries >= 50 then
        timer:stop()
        timer:close()
        vim.notify("Timed out waiting for Dataview", vim.log.levels.ERROR)
      end
    end))
  end)
end

return M
