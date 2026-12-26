-- Blood (https://github.com/anomalyco/blood): highlighting, indentation, language server

-- PINNED ON PURPOSE: nothing updates these by itself.
-- The files in dotfiles/nvim/blood are copied from `editors/nvim` in the Blood repo, because
-- cloning all of it takes 300 MB. Their highlight queries must match the parser, so bump both
-- together:
--   1. copy the latest files, and set FILES_COMMIT to the commit this prints:
--        d=$(mktemp -d) && git clone --depth 1 --filter=blob:none --sparse https://github.com/anomalyco/blood "$d" &&
--        git -C "$d" sparse-checkout set editors/nvim && cd "$d/editors/nvim" &&
--        cp -R ftdetect ftplugin indent lua queries ../../LICENSE ~/code/dotfiles/nvim/blood/ && git rev-parse HEAD
--   2. set PARSER_COMMIT to the latest commit on https://github.com/anomalyco/tree-sitter-blood
--   3. restart nvim and run `:TSInstall! blood`
-- Last bumped: 2026-12-25, with Blood 0.0.23
-- FILES_COMMIT = 64a65211be039dd8d27e445c0431245c74540f3c
local PARSER_COMMIT = "53868306130cb4039580b2d12bf9d57684f93ab8"

-- yvhn/treesitter.lua installs the parser if it is missing.
-- On Apple Silicon this needs an arm64 `tree-sitter` CLI: an Intel one builds a parser that
-- nvim can't load, and highlighting silently stays off. Check: `file -L $(which tree-sitter)`

-- ~/.config/nvim/lua is a symlink into dotfiles, and the copied files sit next to its target
local nvim_dotfiles = vim.fs.dirname(vim.uv.fs_realpath(vim.fn.stdpath("config") .. "/lua"))

return {
	dir = nvim_dotfiles .. "/blood",
	name = "blood.nvim",
	lazy = false,
	-- `init`, not `config`: this must run before nvim-treesitter loads, or it skips Blood as unknown
	init = function()
		vim.api.nvim_create_autocmd("User", {
			pattern = "TSUpdate",
			callback = function()
				require("nvim-treesitter.parsers").blood = {
					install_info = {
						url = "https://github.com/anomalyco/tree-sitter-blood",
						revision = PARSER_COMMIT,
					},
				}
			end,
		})
	end,
	config = function()
		-- Not in lsp.lua, because Mason would try to install every server listed there
		if vim.fn.executable("blood") == 1 then
			vim.lsp.config("blood", {
				cmd = { "blood", "lsp" },
				filetypes = { "blood" },
				root_markers = { "workspace.blood", "package.blood", ".git" },
			})
			vim.lsp.enable("blood")
		end
	end,
}
