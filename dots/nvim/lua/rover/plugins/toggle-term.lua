local compile_terminal
local last_compile_command

local function default_compile_command()
	local filename = vim.api.nvim_buf_get_name(0)
	if filename == "" then
		return ""
	end

	filename = vim.fn.fnamemodify(filename, ":p")
	local file = vim.fn.shellescape(filename)
	local output = vim.fn.shellescape(vim.fn.fnamemodify(filename, ":r"))
	local ft = vim.bo.filetype

	if ft == "c" then
		return ("cc -std=c17 -Wall -Wextra -g %s -o %s && %s"):format(file, output, output)
	elseif ft == "cpp" or ft == "cxx" then
		return ("c++ -std=c++20 -Wall -Wextra -g %s -o %s && %s"):format(file, output, output)
	elseif ft == "python" then
		return ("python3 %s"):format(file)
	elseif ft == "lua" then
		return ("lua %s"):format(file)
	elseif ft == "javascript" then
		return ("node %s"):format(file)
	elseif ft == "sh" or ft == "bash" then
		return ("bash %s"):format(file)
	elseif ft == "fish" then
		return ("fish %s"):format(file)
	elseif ft == "rust" then
		return ("rustc %s -o %s && %s"):format(file, output, output)
	elseif ft == "go" then
		return ("go run %s"):format(file)
	end

	return ""
end

local function get_compile_terminal()
	local running = compile_terminal
		and compile_terminal.job_id
		and vim.fn.jobwait({ compile_terminal.job_id }, 0)[1] == -1

	if not running then
		if compile_terminal then
			pcall(function()
				compile_terminal:shutdown()
			end)
		end

		local Terminal = require("toggleterm.terminal").Terminal
		compile_terminal = Terminal:new({
			hidden = true,
			display_name = "Compile",
			direction = "horizontal",
			close_on_exit = false,
			auto_scroll = true,
		})
	end

	return compile_terminal
end

local function run_compile_command(command)
	if vim.api.nvim_buf_get_name(0) ~= "" and vim.bo.modified then
		vim.cmd("update")
	end

	last_compile_command = command
	local terminal = get_compile_terminal()

	if not terminal:is_open() then
		terminal:open(12, "horizontal")
	else
		terminal:focus()
	end

	local cwd = vim.fn.shellescape(vim.fn.getcwd())
	terminal:send(("cd %s && %s"):format(cwd, command))
end

local function prompt_compile()
	vim.ui.input({
		prompt = "Compile command: ",
		default = last_compile_command or default_compile_command(),
	}, function(command)
		if not command or command:match("^%s*$") then
			return
		end
		run_compile_command(command)
	end)
end

local function repeat_compile()
	if not last_compile_command then
		vim.notify("No previous compile command.", vim.log.levels.INFO)
		return
	end
	run_compile_command(last_compile_command)
end

local function toggle_compile_terminal()
	if not compile_terminal then
		vim.notify("No compile terminal yet. Press <Space>cc first.", vim.log.levels.INFO)
		return
	end
	local terminal = get_compile_terminal()
	terminal:toggle(12, "horizontal")
end

return {
	"akinsho/toggleterm.nvim",
	version = "*",
	cmd = { "ToggleTerm", "ToggleTermSetName" },

	keys = {
		-- Terminal
		{ "<leader>tt", "<cmd>ToggleTerm<CR>", desc = "Toggle horizontal terminal" },
		{ "<leader>tf", "<cmd>ToggleTerm direction=float<CR>", desc = "Toggle floating terminal" },
		{ "<leader>tv", "<cmd>ToggleTerm direction=vertical size=60<CR>", desc = "Toggle vertical terminal" },

		-- Code Compile & Run
		{ "<leader>cc", prompt_compile, desc = "Compile & run" },
		{ "<leader>c.", repeat_compile, desc = "Repeat last compile" },
		{ "<leader>cC", toggle_compile_terminal, desc = "Toggle compile output" },
	},

	opts = {
		size = 15,
		direction = "horizontal",
		start_in_insert = true,
		insert_mappings = true,
		terminal_mappings = true,
		persist_size = true,
		persist_mode = true,
		close_on_exit = true,
		shade_terminals = false,
		auto_scroll = true,
		float_opts = {
			border = "rounded",
			width = function()
				return math.floor(vim.o.columns * 0.85)
			end,
			height = function()
				return math.floor(vim.o.lines * 0.80)
			end,
			winblend = 0,
			title_pos = "center",
		},
		on_open = function(term)
			vim.keymap.set("t", "<C-g>", [[<C-\><C-n>]], {
				buffer = term.bufnr,
				desc = "Exit terminal input mode",
			})
		end,
	},
}
