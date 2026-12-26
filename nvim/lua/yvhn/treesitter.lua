-- Installs whatever is missing and skips the rest. Needs the `tree-sitter` CLI (brew install tree-sitter-cli)
if vim.fn.executable("tree-sitter") == 1 then
	require("nvim-treesitter").install({
		"bash",
		"blood", -- registered and pinned in lazy_plugins/blood.lua
		"c",
		"diff",
		"git_rebase",
		"gitcommit",
		"go",
		"html",
		"javascript",
		"json",
		"lua",
		"markdown",
		"markdown_inline",
		"prisma",
		"python",
		"rust",
		"tmux",
		"toml",
		"tsx",
		"typescript",
		"vim",
		"vimdoc",
		"vue",
	})
end

-- Neovim 0.12+: treesitter highlighting is built-in; enable it per filetype.
-- Fall back to legacy syntax if no parser is available.
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		if not pcall(vim.treesitter.start, args.buf) then
			vim.bo[args.buf].syntax = "on"
		end
	end,
})
