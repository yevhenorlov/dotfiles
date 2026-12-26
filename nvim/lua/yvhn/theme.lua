vim.opt.termguicolors = true
vim.opt.cursorline = true

-- nvim/colors/blood.lua has a dark and a light palette. Neovim sets 'background' from the terminal,
-- and reloads the colorscheme whenever it changes.
vim.cmd.colorscheme("blood")

vim.api.nvim_create_user_command("ToggleTheme", function()
	local current_bg = vim.o.background
	if current_bg == "dark" then
		vim.o.background = "light"
	else
		vim.o.background = "dark"
	end
end, {})

local nnoremap = require("yvhn.keymap").nnoremap
nnoremap("<Leader>tt", vim.cmd.ToggleTheme, {
	desc = "Toggle between light and dark theme",
	silent = true,
})
