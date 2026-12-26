vim.opt.termguicolors = true
vim.opt.cursorline = true

require("rose-pine").setup({
	variant = "auto", -- auto, main, moon, or dawn
	dark_variant = "main", -- main, moon, or dawn
	dim_inactive_windows = false,
	extend_background_behind_borders = true,

	enable = {
		terminal = true,
		legacy_highlights = true, -- Improve compatibility for previous versions of Neovim
		migrations = true, -- Handle deprecated options automatically
	},

	styles = {
		bold = true,
		italic = true,
		transparency = false,
	},

	groups = {
		border = "muted",
		link = "iris",
		panel = "surface",

		error = "love",
		hint = "iris",
		info = "foam",
		note = "pine",
		todo = "rose",
		warn = "gold",

		git_add = "foam",
		git_change = "rose",
		git_delete = "love",
		git_dirty = "rose",
		git_ignore = "muted",
		git_merge = "iris",
		git_rename = "pine",
		git_stage = "iris",
		git_text = "rose",
		git_untracked = "subtle",

		h1 = "iris",
		h2 = "foam",
		h3 = "rose",
		h4 = "gold",
		h5 = "pine",
		h6 = "foam",
	},

	highlight_groups = {
		-- Comment = { fg = "foam" },
		-- VertSplit = { fg = "muted", bg = "muted" },
	},

	before_highlight = function(group, highlight, palette)
		-- Disable all undercurls
		-- if highlight.undercurl then
		--     highlight.undercurl = false
		-- end
		--
		-- Change palette colour
		-- if highlight.fg == palette.pine then
		--     highlight.fg = palette.foam
		-- end
	end,
})

-- blood (nvim/colors/blood.lua) is dark only, so light uses rose-pine, which picks dawn there
local function apply_theme()
	vim.cmd.colorscheme(vim.o.background == "dark" and "blood" or "rose-pine")
end

apply_theme()

-- Neovim sets 'background' from the terminal, and :ToggleTheme sets it by hand
vim.api.nvim_create_autocmd("OptionSet", {
	group = vim.api.nvim_create_augroup("yvhn_theme", { clear = true }),
	pattern = "background",
	nested = true, -- let ColorScheme autocommands run
	callback = apply_theme,
})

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
