-- Persistent VS Code-style bottom terminal toggle
vim.keymap.set("t", "<esc><esc>", "<c-\\><c-n>")

local M = {}

local state = {
	bottom = {
		buf = -1,
		win = -1,
	},
}

local function create_bottom_window(opts)
	opts = opts or {}
	local height = opts.height or math.max(10, math.floor(vim.o.lines * 0.3))

	local buf
	if opts.buf and vim.api.nvim_buf_is_valid(opts.buf) then
		buf = opts.buf
	else
		buf = vim.api.nvim_create_buf(false, true)
	end

	local win = vim.api.nvim_open_win(buf, true, {
		split = "below",
		win = -1,
		height = height,
	})

	vim.wo[win].number = false
	vim.wo[win].relativenumber = false
	vim.wo[win].signcolumn = "no"
	vim.wo[win].winfixheight = true

	return { buf = buf, win = win }
end

local function ensure_terminal(keep_focus)
	local prev_win = vim.api.nvim_get_current_win()
	local need_fresh_buf = not vim.api.nvim_buf_is_valid(state.bottom.buf)
		or vim.bo[state.bottom.buf].buftype ~= "terminal"
		or vim.fn.jobwait({ vim.bo[state.bottom.buf].channel }, 0)[1] ~= -1

	if need_fresh_buf then
		state.bottom.buf = -1
	end

	if not vim.api.nvim_win_is_valid(state.bottom.win) then
		state.bottom = create_bottom_window({ buf = state.bottom.buf })
		if vim.bo[state.bottom.buf].buftype ~= "terminal" then
			vim.cmd.terminal()
		end
	elseif need_fresh_buf then
		vim.api.nvim_set_current_win(state.bottom.win)
		state.bottom.buf = vim.api.nvim_create_buf(false, true)
		vim.api.nvim_win_set_buf(state.bottom.win, state.bottom.buf)
		vim.cmd.terminal()
	end

	if keep_focus and vim.api.nvim_win_is_valid(prev_win) then
		vim.api.nvim_set_current_win(prev_win)
	else
		vim.api.nvim_set_current_win(state.bottom.win)
		vim.cmd("startinsert!")
	end
end

local pop_terminal = function()
	if not vim.api.nvim_win_is_valid(state.bottom.win) then
		ensure_terminal(false)
	else
		vim.api.nvim_win_hide(state.bottom.win)
	end
end

function M.run(cmd)
	ensure_terminal(true)
	local chan = vim.bo[state.bottom.buf].channel
	if chan and chan > 0 then
		vim.api.nvim_chan_send(chan, cmd .. "\n")
		if vim.api.nvim_win_is_valid(state.bottom.win) then
			local last_line = vim.api.nvim_buf_line_count(state.bottom.buf)
			vim.api.nvim_win_set_cursor(state.bottom.win, { last_line, 0 })
		end
	else
		vim.notify("Failed to send command to Neovim terminal", vim.log.levels.ERROR)
	end
end

vim.api.nvim_create_user_command("Terminalpop", pop_terminal, {})

vim.keymap.set({ "n", "t" }, "<space>/", pop_terminal, { desc = "Toggle bottom terminal" })

return M
