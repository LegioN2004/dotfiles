-- Compile and run the current single file (<leader>cc) in the right tmux split
-- (auto-creating a 25% right split when inside tmux), falling back to
-- Neovim's built-in bottom terminal only when running outside tmux.
local terminalpop = require("sethy.terminalpop")

local function build_run_command(ft, file_path)
	local dir = vim.fn.fnamemodify(file_path, ":h")
	local name = vim.fn.fnamemodify(file_path, ":t")
	local base = vim.fn.fnamemodify(file_path, ":t:r")

	local q_dir = vim.fn.shellescape(dir)
	local q_name = vim.fn.shellescape(name)
	local q_base = vim.fn.shellescape(base)
	local q_bin = vim.fn.shellescape("./" .. base)

	-- Use the resolved binary path so interactive shell abbreviations/aliases (e.g. `abbr rm trash` in Fish)
	-- do not intercept `rm -f` when sent to a terminal pane.
	local rm_bin = vim.fn.exepath("rm")
	if rm_bin == "" then
		rm_bin = "/bin/rm"
	elseif rm_bin:match("%s") then
		rm_bin = vim.fn.shellescape(rm_bin)
	end

	local runners = {
		java = string.format("javac %s && java %s && %s -f %s", q_name, q_base, rm_bin, vim.fn.shellescape(base .. ".class")),
		cpp = string.format("g++ -std=c++20 -O2 %s -o %s && %s && %s -f %s", q_name, q_base, q_bin, rm_bin, q_base),
		c = string.format("gcc -O2 %s -o %s && %s && %s -f %s", q_name, q_base, q_bin, rm_bin, q_base),
		go = string.format("go run %s", q_name),
		rust = string.format("rustc %s -o %s && %s && %s -f %s", q_name, q_base, q_bin, rm_bin, q_base),
		javascript = string.format("node %s", q_name),
	}

	local body = runners[ft]
	if not body then
		return nil
	end

	return string.format("cd %s && %s", q_dir, body)
end

local function find_right_tmux_pane()
	if not vim.env.TMUX or not vim.env.TMUX_PANE then
		return nil
	end

	local lines = vim.fn.systemlist({
		"tmux",
		"list-panes",
		"-F",
		"#{pane_id} #{pane_left} #{pane_right} #{pane_top} #{pane_bottom}",
	})
	if vim.v.shell_error ~= 0 or not lines then
		return nil
	end

	local self_pane
	local panes = {}
	for _, line in ipairs(lines) do
		local id, left, right, top, bottom = line:match("^(%%%d+)%s+(%d+)%s+(%d+)%s+(%d+)%s+(%d+)$")
		if id then
			local info = {
				id = id,
				left = tonumber(left),
				right = tonumber(right),
				top = tonumber(top),
				bottom = tonumber(bottom),
			}
			if id == vim.env.TMUX_PANE then
				self_pane = info
			else
				table.insert(panes, info)
			end
		end
	end

	if not self_pane then
		return nil
	end

	local best_id
	local best_left = math.huge
	for _, p in ipairs(panes) do
		local overlaps_y = p.top <= self_pane.bottom and p.bottom >= self_pane.top
		if overlaps_y and p.left > self_pane.right and p.left < best_left then
			best_left = p.left
			best_id = p.id
		end
	end

	return best_id
end

local function create_right_tmux_pane(dir)
	if not vim.env.TMUX or not vim.env.TMUX_PANE then
		return nil
	end

	local out = vim.fn.systemlist({
		"tmux",
		"split-window",
		"-h",
		"-d",
		"-t",
		vim.env.TMUX_PANE,
		"-l",
		"25%",
		"-c",
		dir,
		"-P",
		"-F",
		"#{pane_id}",
	})
	if vim.v.shell_error == 0 and out and out[1] and out[1]:match("^%%%d+$") then
		return out[1]
	end
	return nil
end

local function compile_and_run_single_file()
	local file_path = vim.api.nvim_buf_get_name(0)
	if file_path == "" then
		vim.notify("Save the buffer to a file before compiling.", vim.log.levels.WARN)
		return
	end

	local cmd = build_run_command(vim.bo.filetype, file_path)
	if not cmd then
		vim.notify("Unsupported filetype for <leader>cc: " .. vim.bo.filetype, vim.log.levels.WARN)
		return
	end

	if vim.bo.modified then
		vim.cmd("silent write")
	end

	if vim.env.TMUX and vim.env.TMUX_PANE then
		local right_pane = find_right_tmux_pane()
			or create_right_tmux_pane(vim.fn.fnamemodify(file_path, ":h"))
		if right_pane then
			vim.fn.system({ "tmux", "send-keys", "-t", right_pane, "-l", "--", cmd })
			vim.fn.system({ "tmux", "send-keys", "-t", right_pane, "Enter" })
			return
		end
	end

	terminalpop.run(cmd)
end

vim.keymap.set("n", "<leader>cc", compile_and_run_single_file, {
	desc = "Compile & run single file",
	noremap = true,
	silent = true,
})
