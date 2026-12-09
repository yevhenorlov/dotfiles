-- Rex config, migrated from tmux (prefix ctrl+space) and Ghostty.
-- The tmux setup it replaced is at git tag retire-tmux^.

-- Ctrl+F: pick a project and switch to its session.
require("sessionizer")

-- Prefix pressed twice sends ctrl+space to the program in the pane.
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })

-- Reload config
rex.bind("ctrl+space>r", "client.config.reload")

-- Kill pane
rex.bind("ctrl+space>x", "pane.close")

-- Vim-like pane navigation
rex.bind("ctrl+space>ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+space>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+space>ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+space>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+space>ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+space>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+space>ctrl+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+space>l", "pane.focus", { direction = "right" })

-- Vim-like splitting
rex.bind("ctrl+space>s", "pane.split", { direction = "down" })
rex.bind("ctrl+space>v", "pane.split", { direction = "right" })
