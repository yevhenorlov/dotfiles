-- Dark theme based on the code samples on https://blood-lang.org
-- The terminal half is rex/themes/Blood: keep the shared colors in sync.
--
-- Code uses only red, bone, stone, white, gold and the greys. Green, blue and magenta are for
-- diffs, git and diagnostics.
--
-- This file must not set 'background'. Neovim reloads the active colorscheme when 'background'
-- changes, so setting it here would undo a switch to light (see lua/yvhn/theme.lua).

vim.cmd("highlight clear")
vim.g.colors_name = "blood"

local c = {
	-- from the site
	bg = "#0a0a0a",
	bone = "#e3e1dd", -- text
	red = "#dc1f3a", -- keywords
	bright_red = "#ff4057", -- errors
	stone = "#a8a195", -- types
	white = "#ffffff", -- functions
	gold = "#d1bc8c", -- strings, numbers
	grey = "#8a8a8a", -- comments
	dim = "#686868", -- punctuation
	selection = "#3a3835",

	-- not on the site
	green = "#8fae8b",
	blue = "#8a9fb5",
	magenta = "#b08fa8",
	cyan = "#8fb0ae",
	raised = "#141414", -- cursor line, floats
	bar = "#1a1a1a", -- statusline
	line_nr = "#4f4d49",
	search = "#3d3524",
	add_bg = "#182119",
	delete_bg = "#2a0f13",
	change_bg = "#1a1f24",
	text_bg = "#34424f",
}

-- The red box around `false` on the site
local stamp = { fg = c.bg, bg = c.red, bold = true }

local groups = {
	-- Editor
	Normal = { fg = c.bone, bg = c.bg },
	NormalFloat = { fg = c.bone, bg = c.raised },
	FloatBorder = { fg = c.dim, bg = c.raised },
	FloatTitle = { fg = c.white, bg = c.raised, bold = true },
	Cursor = { fg = c.bg, bg = c.red },
	CursorLine = { bg = c.raised },
	CursorColumn = { bg = c.raised },
	ColorColumn = { bg = c.raised },
	LineNr = { fg = c.line_nr },
	CursorLineNr = { fg = c.bone, bold = true },
	SignColumn = { bg = c.bg },
	FoldColumn = { fg = c.dim, bg = c.bg },
	Folded = { fg = c.grey, bg = c.raised },
	WinSeparator = { fg = c.selection },
	Visual = { bg = c.selection },
	Search = { fg = c.gold, bg = c.search },
	CurSearch = stamp,
	IncSearch = stamp,
	Substitute = stamp,
	MatchParen = { fg = c.white, bg = c.selection, bold = true },
	NonText = { fg = c.line_nr },
	Whitespace = { fg = c.selection },
	SpecialKey = { fg = c.dim },
	Conceal = { fg = c.dim },
	EndOfBuffer = { fg = c.bg },
	Directory = { fg = c.stone, bold = true },
	Title = { fg = c.white, bold = true },
	Question = { fg = c.gold },
	MoreMsg = { fg = c.gold },
	ModeMsg = { fg = c.bone },
	ErrorMsg = { fg = c.bright_red },
	WarningMsg = { fg = c.gold },
	QuickFixLine = { bg = c.selection },
	Pmenu = { fg = c.bone, bg = c.raised },
	PmenuSel = { bg = c.selection },
	PmenuSbar = { bg = c.raised },
	PmenuThumb = { bg = c.selection },
	StatusLine = { fg = c.bone, bg = c.bar },
	StatusLineNC = { fg = c.dim, bg = c.raised },
	TabLine = { fg = c.grey, bg = c.raised },
	TabLineFill = { bg = c.raised },
	TabLineSel = { fg = c.white, bg = c.bg, bold = true },
	WinBar = { fg = c.bone, bold = true },
	WinBarNC = { fg = c.dim },
	SpellBad = { sp = c.bright_red, undercurl = true },
	SpellCap = { sp = c.gold, undercurl = true },
	SpellLocal = { sp = c.blue, undercurl = true },
	SpellRare = { sp = c.magenta, undercurl = true },

	-- Code
	Comment = { fg = c.grey, italic = true },
	Constant = { fg = c.gold },
	String = { fg = c.gold },
	Identifier = { fg = c.bone },
	Function = { fg = c.white },
	Statement = { fg = c.red },
	Operator = { fg = c.dim },
	PreProc = { fg = c.red },
	Type = { fg = c.stone },
	StorageClass = { fg = c.red },
	Structure = { fg = c.red },
	Typedef = { fg = c.red },
	Special = { fg = c.bone },
	SpecialChar = { fg = c.gold },
	Delimiter = { fg = c.dim },
	Tag = { fg = c.red },
	Underlined = { fg = c.gold, underline = true },
	Error = { fg = c.bright_red },
	Todo = { fg = c.white, bold = true },

	["@variable"] = { fg = c.bone },
	["@variable.builtin"] = { fg = c.red },
	["@variable.special"] = { fg = c.red }, -- `self` in Blood
	["@variable.parameter"] = { fg = c.bone },
	["@variable.member"] = { fg = c.bone },
	["@property"] = { fg = c.bone },
	["@constant"] = { fg = c.stone }, -- includes enum variants, which the site draws as types
	["@constant.builtin"] = { fg = c.gold }, -- nil, null
	["@module"] = { fg = c.bone },
	["@constructor"] = { fg = c.stone },
	["@type.builtin"] = { fg = c.stone },
	["@function.builtin"] = { fg = c.white },
	["@attribute"] = { fg = c.white },
	["@attribute.builtin"] = { fg = c.white },
	["@string.escape"] = { fg = c.gold, bold = true },
	["@string.special"] = { fg = c.gold },
	["@string.regexp"] = { fg = c.gold },
	["@punctuation"] = { fg = c.dim },
	["@punctuation.special"] = { fg = c.dim },
	["@tag"] = { fg = c.red },
	["@tag.builtin"] = { fg = c.red },
	["@tag.attribute"] = { fg = c.bone },
	["@tag.delimiter"] = { fg = c.dim },
	["@markup.heading"] = { fg = c.white, bold = true },
	["@markup.link"] = { fg = c.stone },
	["@markup.link.url"] = { fg = c.gold, underline = true },
	["@markup.raw"] = { fg = c.gold },
	["@markup.quote"] = { fg = c.grey, italic = true },
	["@markup.list"] = { fg = c.red },

	LspReferenceText = { bg = c.selection },
	LspReferenceRead = { bg = c.selection },
	LspReferenceWrite = { bg = c.selection },
	LspInlayHint = { fg = c.dim, italic = true },
	LspSignatureActiveParameter = { fg = c.gold, bold = true },

	-- Diffs
	Added = { fg = c.green },
	Changed = { fg = c.blue },
	Removed = { fg = c.red },
	DiffAdd = { bg = c.add_bg },
	DiffDelete = { fg = c.dim, bg = c.delete_bg },
	DiffChange = { bg = c.change_bg },
	DiffText = { bg = c.text_bg },
	diffFile = { fg = c.gold, bold = true },
	diffIndexLine = { fg = c.grey },
	diffLine = { fg = c.magenta },
	diffSubname = { fg = c.grey },
	gitKeyword = { fg = c.grey },
	gitIdentityKeyword = { fg = c.grey },
	GitSignsAdd = { fg = c.green },
	GitSignsChange = { fg = c.blue },
	GitSignsDelete = { fg = c.red },

	-- Fugitive links these to code groups by default, which would make some of them keyword red.
	-- Here red only means removed.
	fugitiveHeader = { fg = c.grey },
	fugitiveHelpTag = { fg = c.grey },
	fugitiveSymbolicRef = { fg = c.white },
	fugitiveHash = { fg = c.gold },
	fugitiveCount = { fg = c.dim },
	fugitiveHeading = { fg = c.bone, bold = true },
	fugitiveUntrackedHeading = { fg = c.bone, bold = true },
	fugitiveUnstagedHeading = { fg = c.bone, bold = true },
	fugitiveStagedHeading = { fg = c.bone, bold = true },
	fugitiveUntrackedModifier = { fg = c.grey },
	fugitiveUnstagedModifier = { fg = c.gold },
	fugitiveStagedModifier = { fg = c.green },
	FugitiveblameTime = { fg = c.grey },
	FugitiveblameBoundary = { fg = c.grey },

	-- Plugins
	MiniStatuslineModeNormal = stamp,
	MiniStatuslineModeInsert = { fg = c.bg, bg = c.bone, bold = true },
	MiniStatuslineModeVisual = { fg = c.bg, bg = c.gold, bold = true },
	MiniStatuslineModeReplace = { fg = c.bg, bg = c.bright_red, bold = true },
	MiniStatuslineModeCommand = { fg = c.bg, bg = c.stone, bold = true },
	MiniStatuslineModeOther = { fg = c.bg, bg = c.grey, bold = true },
	MiniStatuslineDevinfo = { fg = c.bone, bg = c.selection },
	MiniStatuslineFileinfo = { fg = c.bone, bg = c.selection },
	MiniStatuslineFilename = { fg = c.stone, bg = c.bar },
	MiniStatuslineInactive = { fg = c.dim, bg = c.raised },
	TelescopeBorder = { fg = c.dim },
	TelescopeTitle = { fg = c.white, bold = true },
	TelescopeSelection = { bg = c.selection },
	TelescopeMatching = { fg = c.red, bold = true },
	TelescopePromptPrefix = { fg = c.red },
	CmpItemAbbrMatch = { fg = c.red, bold = true },
	CmpItemAbbrMatchFuzzy = { fg = c.red, bold = true },
	CmpItemKind = { fg = c.stone },
	CmpItemMenu = { fg = c.grey },
	TreesitterContext = { bg = c.raised },
}

for name, color in pairs({
	Error = c.bright_red,
	Warn = c.gold,
	Info = c.blue,
	Hint = c.grey,
	Ok = c.green,
}) do
	groups["Diagnostic" .. name] = { fg = color }
	groups["DiagnosticUnderline" .. name] = { sp = color, undercurl = true }
end

for name, spec in pairs(groups) do
	vim.api.nvim_set_hl(0, name, spec)
end

-- :terminal, same order as the palette in rex/themes/Blood
for i, color in ipairs({
	"#1a1a1a", c.red, c.green, c.gold, c.blue, c.magenta, c.cyan, c.bone,
	c.dim, c.bright_red, "#a9c7a5", "#e3d2a8", "#a5b9ce", "#c9a9c1", "#a9c9c7", c.white,
}) do
	vim.g["terminal_color_" .. (i - 1)] = color
end
