local M = {}

local transparent_groups = {
	-- Core windows & gutters
	"Normal",
	"NormalNC",
	"NormalSB",
	"SignColumn",
	"FoldColumn",
	"LineNr",
	"CursorLineNr",
	"EndOfBuffer",
	"MsgArea",
	-- Floating windows & borders
	"NormalFloat",
	"FloatBorder",
	"FloatTitle",
	"FloatFooter",
	"LspInfoBorder",
	"DiagnosticFloatingError",
	"DiagnosticFloatingWarn",
	"DiagnosticFloatingInfo",
	"DiagnosticFloatingHint",
	"DiagnosticFloatingOk",
	-- Completion & popup menus (keep PmenuSel visible)
	"Pmenu",
	"PmenuSbar",
	"PmenuThumb",
	"PmenuExtra",
	-- Statusline, tabline, winbar
	"StatusLine",
	"StatusLineNC",
	"TabLine",
	"TabLineFill",
	"TabLineSel",
	"WinBar",
	"WinBarNC",
	-- Telescope
	"TelescopeNormal",
	"TelescopeBorder",
	"TelescopePromptNormal",
	"TelescopePromptBorder",
	"TelescopeResultsNormal",
	"TelescopeResultsBorder",
	"TelescopePreviewNormal",
	"TelescopePreviewBorder",
	"TelescopePromptTitle",
	"TelescopeResultsTitle",
	"TelescopePreviewTitle",
	-- Snacks (Explorer / Picker)
	"SnacksNormal",
	"SnacksNormalNC",
	"SnacksPicker",
	"SnacksPickerBorder",
	"SnacksPickerList",
	"SnacksPickerInput",
	"SnacksPickerPreview",
	"SnacksPickerTitle",
	-- Plugin floats & sidebars
	"MasonNormal",
	"LazyNormal",
	"TroubleNormal",
	"TroubleNormalNC",
	"NoiceCmdlinePopup",
	"NoiceCmdlinePopupBorder",
	"NoicePopup",
	"NoicePopupBorder",
	"NoicePopupmenu",
	"NoicePopupmenuBorder",
	"NoiceMini",
	"WhichKeyNormal",
	"WhichKeyBorder",
	"InclineNormal",
	"InclineNormalNC",
}

local function clear_bg(name)
	local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
	if not hl then
		return
	end
	if hl.bg ~= nil or hl.ctermbg ~= nil then
		hl.bg = nil
		hl.ctermbg = nil
		if name == "TabLineSel" then
			hl.bold = true
		end
		vim.api.nvim_set_hl(0, name, hl)
	end
end

function M.apply()
	for _, group in ipairs(transparent_groups) do
		clear_bg(group)
	end
	-- Keep floating borders crisp and clearly visible against transparent backgrounds
	for _, border_hl in ipairs({ "FloatBorder", "NoicePopupBorder", "LspInfoBorder" }) do
		vim.api.nvim_set_hl(0, border_hl, { fg = "#e2e8f0", bg = "none" })
	end
end

local group = vim.api.nvim_create_augroup("UserTransparency", { clear = true })
vim.api.nvim_create_autocmd({ "ColorScheme", "VimEnter" }, {
	group = group,
	callback = function()
		M.apply()
	end,
})
vim.api.nvim_create_autocmd("User", {
	group = group,
	pattern = { "VeryLazy", "LazyDone" },
	callback = function()
		M.apply()
	end,
})

return M
