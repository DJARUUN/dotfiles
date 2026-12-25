vim.bo.commentstring = "; %s"

-- Lined up arguments make vim-sleuth guess the wrong indent
vim.b.sleuth_automatic = 0

-- Highlights the paren you are currently standing in, like matchparen but always

local match_id, match_win

local function update(ev)
	if match_id then
		pcall(vim.fn.matchdelete, match_id, match_win)

		match_id = nil
	end

	if ev.event == "BufLeave" or ev.event == "WinLeave" then
		return
	end
	-- on an opening bracket in normal mode, only show the built-in matchparen
	local col = vim.fn.col(".")

	if vim.fn.mode() == "n" and vim.fn.getline("."):sub(col, col):match("[(%[]") then
		return
	end

	local skip = [[synIDattr(synID(line('.'), col('.'), 0), 'name') =~# 'blissString\|blissComment']]

	local open = vim.fn.searchpairpos("[([]", "", "[)\\]]", "bnW", skip)

	local close = vim.fn.searchpairpos("[([]", "", "[)\\]]", "cnW", skip)

	if open[1] > 0 and close[1] > 0 then
		match_win = vim.api.nvim_get_current_win()

		match_id = vim.fn.matchaddpos("MatchParen", { open, close })
	end
end

vim.api.nvim_create_autocmd({
	"CursorMoved",
	"CursorMovedI",
	"TextChanged",
	"TextChangedI",
	"InsertEnter",
	"InsertLeave",
	"BufEnter",
	"BufLeave",
	"WinLeave",
}, { buffer = 0, callback = update })

-- Highlights extraneous opening parens, closing parens are done in syntax but this needs some simple logic not possible in regex

local ns = vim.api.nvim_create_namespace("bliss_unclosed")

local function mark_unclosed()
	vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)

	local skip = [[synIDattr(synID(line('.'), col('.'), 0), 'name') =~# 'blissString\|blissComment']]

	local cursor = vim.fn.getcurpos()

	vim.fn.cursor(vim.fn.line("$"), vim.v.maxcol)

	local open = vim.fn.searchpairpos("[([]", "", "[)\\]]", "bcnW", skip)

	vim.fn.setpos(".", cursor)

	if open[1] > 0 then
		vim.api.nvim_buf_add_highlight(0, ns, "DiagnosticError", open[1] - 1, open[2] - 1, open[2])
	end
end

vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "TextChangedP" }, { buffer = 0, callback = mark_unclosed })

vim.schedule(mark_unclosed)
