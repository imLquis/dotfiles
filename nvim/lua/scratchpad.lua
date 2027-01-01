-- Scratchpads: a folder of notes-in-progress. Write in as many as you like, switch between
-- them in neo-tree or the buffer tabs, and :Send one when it's done. :Send turns it into a new
-- note in the Obsidian vault's Ideas/Notes folder, built from Templates/Scratchpad Template.md, and
-- deletes the scratchpad. The first line is the title (a leading "# " is dropped).
-- :Send never overwrites a note: if the name is taken, it adds " 2", " 3", ...
--
-- In Neovide (the Hyper+N pop-up, OmniWM slot 1; Hyper+Shift+N tiles it) it starts in the scratchpad folder with the
-- tree open, saves scratchpads by itself, and takes the wallpaper colours like Obsidian.
-- Cmd+N: new scratchpad. Cmd+Enter: :Send.
local M = {}

local vault = vim.fn.expand("~/Library/Mobile Documents/iCloud~md~obsidian/Documents/My Vault")
M.config = {
  dir = vim.fn.expand("~/.local/share/scratchpad"), -- outside iCloud on purpose
  folder = vault .. "/Ideas/Notes", -- Ideas/ itself keeps only the Ideas dashboard and the Ideas Inbox
  template = vault .. "/Templates/Scratchpad Template.md",
  font = "BlexMono Nerd Font Mono:h14", -- Rex's font
}

local fallback_template = "---\ntags:\n  - idea\n  - scratchpad\nstatus: new\ndate: {{date:YYYY-MM-DD}}\n---\n\n# {{title}}\n\n{{content}}\n"

-- Obsidian's {{date:FORMAT}} tokens, the common ones
local date_tokens = { YYYY = "%Y", YY = "%y", MM = "%m", DD = "%d", HH = "%H", mm = "%M", ss = "%S" }
local function format_date(fmt)
  -- runs of the same letter (YYYY, MM, ...) become strftime codes; anything else stays
  local out, i = {}, 1
  while i <= #fmt do
    local c = fmt:sub(i, i)
    local j = i
    while fmt:sub(j + 1, j + 1) == c do j = j + 1 end
    local run = fmt:sub(i, j)
    table.insert(out, date_tokens[run] or (run:gsub("%%", "%%%%")))
    i = j + 1
  end
  return os.date(table.concat(out))
end

local function read(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local text = f:read("*a")
  f:close()
  return text
end

local function is_scratch(path)
  return vim.fs.dirname(path) == M.config.dir and path:match("%.md$") ~= nil
end

-- Scratchpads, the most recently changed first
local function scratchpads()
  local files = {}
  for name, kind in vim.fs.dir(M.config.dir) do
    local path = M.config.dir .. "/" .. name
    if kind == "file" and is_scratch(path) then
      table.insert(files, { path = path, mtime = vim.uv.fs_stat(path).mtime.sec })
    end
  end
  table.sort(files, function(a, b) return a.mtime > b.mtime end)
  return vim.tbl_map(function(f) return f.path end, files)
end

local function refresh_tree()
  pcall(function() require("neo-tree.sources.manager").refresh("filesystem") end)
end

-- Title from the first non-empty line, the body from everything after it
local function split(lines)
  local first
  for i, line in ipairs(lines) do
    if line:match("%S") then first = i break end
  end
  if not first then return nil end
  local title = vim.trim((lines[first]:gsub("^#+%s*", "")))
  local body = vim.list_slice(lines, first + 1)
  while #body > 0 and not body[1]:match("%S") do table.remove(body, 1) end
  while #body > 0 and not body[#body]:match("%S") do table.remove(body) end
  return title, table.concat(body, "\n")
end

-- A file name Obsidian accepts: no / \ : * ? " < > | # ^ [ ]
local function file_name(title)
  local name = title:gsub('[/\\:%*%?"<>|#%^%[%]]', ""):gsub("%s+", " ")
  name = vim.trim(name):sub(1, 80)
  if name == "" or name:match("^%.") then name = "Scratchpad " .. os.date("%Y-%m-%d %H%M") end
  return name
end

-- Create a file, never replacing one: O_EXCL ("wx") fails if it exists
local function create(folder, name, text)
  vim.fn.mkdir(folder, "p")
  for n = 1, 100 do
    local path = string.format("%s/%s%s.md", folder, name, n == 1 and "" or " " .. n)
    local fd = vim.uv.fs_open(path, "wx", tonumber("644", 8))
    if fd then
      local ok = vim.uv.fs_write(fd, text) == #text and vim.uv.fs_fsync(fd)
      vim.uv.fs_close(fd)
      if ok then return path end
      vim.uv.fs_unlink(path)
      return nil, "could not write " .. path
    end
  end
  return nil, "too many files named " .. name
end

-- A new, empty scratchpad, named after the time unless you give a name
function M.new(name)
  name = (name and name ~= "") and file_name(name) or os.date("%Y-%m-%d %H%M%S")
  local path, err = create(M.config.dir, name, "")
  if not path then
    vim.notify("No new scratchpad: " .. err, vim.log.levels.ERROR)
    return
  end
  vim.cmd.edit(vim.fn.fnameescape(path))
  refresh_tree()
end

function M.send()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].buftype ~= "" then
    vim.notify("Go to a scratchpad first, then :Send", vim.log.levels.WARN)
    return
  end
  local title, body = split(vim.api.nvim_buf_get_lines(buf, 0, -1, false))
  if not title then
    vim.notify("Scratchpad is empty, nothing sent", vim.log.levels.WARN)
    return
  end
  local name = file_name(title)
  local text = read(M.config.template) or fallback_template
  -- functions as replacements, so % in the note or title stays as it is
  text = text:gsub("{{date:([^}]+)}}", format_date)
  text = text:gsub("{{date}}", function() return os.date("%Y-%m-%d") end)
  text = text:gsub("{{time}}", function() return os.date("%H:%M") end)
  text = text:gsub("{{title}}", function() return name end)
  text = text:gsub("{{content}}", function() return body end)
  if not text:match("\n$") then text = text .. "\n" end

  local path, err = create(M.config.folder, name, text)
  if not path then
    vim.notify("Not sent: " .. err, vim.log.levels.ERROR)
    return
  end
  vim.notify("Sent to Ideas: " .. vim.fn.fnamemodify(path, ":t"))

  -- A scratchpad is done once the note is safely on disk: delete it, go to the next one
  local file = vim.api.nvim_buf_get_name(buf)
  if is_scratch(file) then
    vim.uv.fs_unlink(file)
    local next = scratchpads()[1]
    if next then vim.cmd.edit(vim.fn.fnameescape(next)) else M.new() end
    if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
    refresh_tree()
  end
end

-- Neovide has no terminal behind it, so the transparent background turns black. Give it the
-- wallpaper colours Obsidian uses: the editor on bg0 (Obsidian's base), the tree and floating
-- windows on bg_d (its mantle). Read each time, so a new wallpaper comes through too.
local function neovide_colors()
  local ok, c = pcall(dofile, vim.fn.expand("~/.cache/wallpaper/nvim.lua"))
  if not ok or type(c) ~= "table" then c = { bg0 = "#1e222a", bg_d = "#181b20" } end
  local function bg(group, color)
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    hl.bg = color
    vim.api.nvim_set_hl(0, group, hl)
  end
  for _, g in ipairs({ "Normal", "NormalNC", "EndOfBuffer", "SignColumn", "StatusLine", "MsgArea" }) do bg(g, c.bg0) end
  for _, g in ipairs({ "NormalFloat", "FloatBorder", "FloatTitle", "Pmenu", "SnacksNormal", "SnacksPicker",
    "SnacksPickerBorder", "WhichKeyNormal", "NeoTreeNormal", "NeoTreeNormalNC", "NeoTreeEndOfBuffer" }) do
    bg(g, c.bg_d)
  end
end

local function neovide()
  vim.o.guifont = M.config.font
  vim.g.neovide_opacity = 1.0
  vim.g.neovide_padding_top, vim.g.neovide_padding_left, vim.g.neovide_padding_right = 8, 8, 8

  -- Mac keys: paste everywhere (y and p already use the clipboard), new scratchpad, send
  vim.keymap.set("i", "<D-v>", "<C-r><C-o>+", { desc = "Paste" })
  vim.keymap.set("c", "<D-v>", "<C-r>+", { desc = "Paste" })
  vim.keymap.set({ "n", "x" }, "<D-v>", '"+p', { desc = "Paste" })
  vim.keymap.set("x", "<D-c>", '"+y', { desc = "Copy" })
  vim.keymap.set({ "n", "i" }, "<D-n>", function() vim.cmd.stopinsert() M.new() end, { desc = "New scratchpad" })
  vim.keymap.set({ "n", "i" }, "<D-CR>", function() vim.cmd.stopinsert() M.send() end, { desc = "Send to Obsidian" })

  vim.api.nvim_create_autocmd("VimEnter", {
    nested = true, -- so opening a file runs its BufRead and FileType autocmds
    once = true,
    callback = function()
      -- after VimEnter, so this runs after colorscheme.lua's transparency autocmd
      vim.api.nvim_create_autocmd("ColorScheme", { callback = neovide_colors })
      neovide_colors()
      if vim.fn.argc() > 0 then return end
      vim.fn.chdir(M.config.dir)
      local last = scratchpads()[1]
      if last then vim.cmd.edit(vim.fn.fnameescape(last)) else M.new() end
      pcall(vim.cmd, "Neotree show dir=" .. vim.fn.fnameescape(M.config.dir))
    end,
  })
end

function M.setup()
  vim.fn.mkdir(M.config.dir, "p")
  vim.api.nvim_create_user_command("Send", M.send, { desc = "Send this buffer to Obsidian Ideas" })
  vim.api.nvim_create_user_command("Scratch", function(o) M.new(o.args) end,
    { nargs = "?", desc = "New scratchpad (optional name)" })

  -- Save scratchpads whenever you pause, leave insert mode or switch away
  vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "FocusLost", "BufLeave", "VimLeavePre" }, {
    group = vim.api.nvim_create_augroup("scratchpad_autosave", { clear = true }),
    pattern = M.config.dir .. "/*.md",
    callback = function(ev)
      if vim.bo[ev.buf].modified and vim.uv.fs_stat(ev.match) then
        vim.api.nvim_buf_call(ev.buf, function() vim.cmd("silent! write") end)
      end
    end,
  })

  if vim.g.neovide then neovide() end
end

return M
