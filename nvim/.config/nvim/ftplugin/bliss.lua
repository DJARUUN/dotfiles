vim.bo.commentstring = "; %s"

-- Lined up arguments make vim-sleuth guess the wrong indent
vim.b.sleuth_automatic = 0

-- Highlights the brackets around the cursor, and an opening bracket that is never closed
-- Extraneous closing brackets are done in the syntax file

local ns = vim.api.nvim_create_namespace("bliss_brackets")

local function update(ev)
	vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)

	---@diagnostic disable-next-line: deprecated
	local cursor_row, cursor_col = unpack(vim.api.nvim_win_get_cursor(0))

	local function is_before_cursor(pos)
		return pos.row < cursor_row or (pos.row == cursor_row and pos.col < cursor_col)
	end

	local function mark(pos, group)
		vim.api.nvim_buf_set_extmark(0, ns, pos.row - 1, pos.col, { end_col = pos.col + 1, hl_group = group })
	end

	local unclosed = {}
	local around_cursor

	for row, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
		local in_string = false
		local escaped

		for i, char in line:gmatch('()([()%[%]";\\])') do
			local pos = { row = row, col = i - 1 }

			if in_string then
				if i == escaped then
					escaped = nil
				elseif char == "\\" then
					escaped = i + 1
				elseif char == '"' then
					in_string = false
				end
			elseif char == '"' then
				in_string = true
			elseif char == ";" then
				break
			elseif char == "(" or char == "[" then
				table.insert(unclosed, pos)
			elseif char == ")" or char == "]" then
				local open = table.remove(unclosed)

				if open and not around_cursor and is_before_cursor(open) and not is_before_cursor(pos) then
					around_cursor = { open, pos }
				end
			end
		end
	end

	if #unclosed > 0 then
		mark(unclosed[#unclosed], "DiagnosticError")
	end

	-- On an opening bracket in normal mode, only show the built-in matchparen
	local on_open = vim.fn.mode() == "n"
		and vim.api.nvim_get_current_line():sub(cursor_col + 1, cursor_col + 1):match("[(%[]")

	if around_cursor and not on_open and ev.event ~= "BufLeave" and ev.event ~= "WinLeave" then
		mark(around_cursor[1], "MatchParen")
		mark(around_cursor[2], "MatchParen")
	end
end

-- Clearing first so reopening the file with :e doesn't add it twice
local group = vim.api.nvim_create_augroup("bliss_brackets", { clear = false })

vim.api.nvim_clear_autocmds({ group = group, buffer = 0 })
vim.api.nvim_create_autocmd({
	"CursorMoved",
	"CursorMovedI",
	"TextChanged",
	"TextChangedI",
	"TextChangedP",
	"InsertEnter",
	"InsertLeave",
	"BufEnter",
	"BufLeave",
	"WinLeave",
}, { group = group, buffer = 0, callback = update })
