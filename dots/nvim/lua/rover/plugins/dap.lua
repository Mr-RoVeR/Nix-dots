return {
	{
		"mfussenegger/nvim-dap",

		dependencies = {
			"nvim-neotest/nvim-nio",
			"rcarriga/nvim-dap-ui",
			"theHamsta/nvim-dap-virtual-text",
		},

		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			-- Debugger UI
			dapui.setup()

			-- Inline variable values
			require("nvim-dap-virtual-text").setup({
				commented = true,
				virt_text_pos = "inline",
				highlight_changed_variables = true,
			})

			-- Automatically open/close the debugging UI
			dap.listeners.after.event_initialized["dapui_config"] = function()
				dapui.open()
			end

			dap.listeners.before.event_terminated["dapui_config"] = function()
				dapui.close()
			end

			dap.listeners.before.event_exited["dapui_config"] = function()
				dapui.close()
			end

			-- C / C++ debugger: CodeLLDB
			local codelldb = vim.fn.exepath("codelldb")

			if codelldb and vim.fn.executable(codelldb) == 1 then
				dap.adapters.codelldb = {
					type = "executable",
					command = codelldb,
					args = {},
				}

				local function executable()
					return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
				end

				local function arguments()
					local args = vim.fn.input("Arguments: ")
					return vim.split(args, "%s+", {
						trimempty = true,
					})
				end

				dap.configurations.cpp = {
					{
						name = "Launch C++ executable",
						type = "codelldb",
						request = "launch",
						program = executable,
						cwd = "${workspaceFolder}",
						args = arguments,
						stopOnEntry = false,
					},
				}

				dap.configurations.c = vim.deepcopy(dap.configurations.cpp)
				dap.configurations.c[1].name = "Launch C executable"
			else
				vim.notify("CodeLLDB not found. Check CODELLDB environment variable.", vim.log.levels.WARN)
			end

			-- Debugger keymaps
			local map = vim.keymap.set

			-- Breakpoints
			map("n", "<leader>bb", dap.toggle_breakpoint, {
				desc = "Toggle breakpoint",
			})

			map("n", "<leader>bB", function()
				dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
			end, {
				desc = "Conditional breakpoint",
			})

			map("n", "<leader>bx", dap.clear_breakpoints, {
				desc = "Clear all breakpoints",
			})

			-- Execution
			map("n", "<leader>bc", dap.continue, {
				desc = "Continue",
			})

			map("n", "<leader>bi", dap.step_into, {
				desc = "Step into",
			})

			map("n", "<leader>bo", dap.step_over, {
				desc = "Step over",
			})

			map("n", "<leader>bu", dap.step_out, {
				desc = "Step out",
			})

			map("n", "<leader>br", dap.restart, {
				desc = "Restart debugging",
			})

			map("n", "<leader>bt", dap.terminate, {
				desc = "Terminate debugging",
			})

			map("n", "<leader>bl", dap.run_last, {
				desc = "Run last debug configuration",
			})

			-- Inspection
			map("n", "<leader>bv", dapui.toggle, {
				desc = "Toggle debugger UI",
			})

			map({ "n", "v" }, "<leader>be", dapui.eval, {
				desc = "Evaluate expression",
			})

			map("n", "<leader>bR", dap.repl.toggle, {
				desc = "Toggle debugger REPL",
			})
		end,
	},

	-- Python
	{
		"mfussenegger/nvim-dap-python",

		ft = "python",

		dependencies = {
			"mfussenegger/nvim-dap",
		},

		config = function()
			local adapter = vim.fn.exepath("debugpy-adapter")

			if adapter == "" then
				vim.notify("debugpy-adapter not found. Check your Nix packages.", vim.log.levels.ERROR)
				return
			end

			require("dap-python").setup(adapter)
		end,
	},

	-- Go
	{
		"leoluz/nvim-dap-go",

		ft = "go",

		dependencies = {
			"mfussenegger/nvim-dap",
		},

		config = function()
			require("dap-go").setup()
		end,
	},
}
