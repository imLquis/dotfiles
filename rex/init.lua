-- Migrated from Ghostty (~/Library/Application Support/com.mitchellh.ghostty/config.ghostty)

-- config.ghostty:65 keybind = cmd+shift+enter=toggle_fullscreen
rex.bind("shift+cmd+enter", "client.window.fullscreen.toggle")

-- Ctrl-a as a tmux-style prefix
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" }) -- Ctrl-a |
rex.bind("ctrl+a>-", "pane.split", { direction = "down" }) -- Ctrl-a -
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+a>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+a>s", "session.switch")

-- Resize Vim-style
rex.bind("ctrl+a>shift+h", "pane.resize", { direction = "left", amount = 5 })
rex.bind("ctrl+a>shift+l", "pane.resize", { direction = "right", amount = 5 })
rex.bind("ctrl+a>shift+j", "pane.resize", { direction = "down", amount = 5 })
rex.bind("ctrl+a>shift+k", "pane.resize", { direction = "up", amount = 5 })

-- Ctrl-a twice sends a real Ctrl-a (start of line in the shell)
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Move between panes with Ctrl-a h/j/k/l (directional focus has its own actions,
-- pane.focus.left etc.). After editing this file run `rex config reload`: quitting
-- the app leaves the Rex server running with the old config.
rex.bind("ctrl+a>h", "pane.focus.left")
rex.bind("ctrl+a>j", "pane.focus.down")
rex.bind("ctrl+a>k", "pane.focus.up")
rex.bind("ctrl+a>l", "pane.focus.right")

-- Word / line deletion (zsh vi insert mode binds the keys these send, see ~/.zshrc)
rex.bind("alt+backspace", "pane.send_key", { key = "ctrl+w" }) -- delete word left
rex.bind("alt+delete", "pane.send_key", { key = "alt+d" }) -- delete word right
rex.bind("cmd+backspace", "pane.send_key", { key = "ctrl+u" }) -- delete to line start
rex.bind("cmd+delete", "pane.send_key", { key = "ctrl+k" }) -- delete to line end

-- move tabs to a new space
rex.bind("ctrl+a>shift+1", "pane.move_to_new_tab")
rex.bind("ctrl+a>m", "pane.move_to_tab")
rex.bind("ctrl+a>,", "client.tab.rename")

-- rename session like in tmux babyyy
rex.bind("ctrl+a>shift+4", "session.rename")
