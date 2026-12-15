return {
	{
		"mfussenegger/nvim-dap",
		event = "VeryLazy",

		dependencies = {
			"nvim-neotest/nvim-nio",
			"rcarriga/nvim-dap-ui",
			"theHamsta/nvim-dap-virtual-text",
		},

		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			dapui.setup()

			require("nvim-dap-virtual-text").setup({
				commented = true,
				virt_text_pos = "inline",
				highlight_changed_variables = true,
			})

			dap.listeners.after.event_initialized["dapui_config"] = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated["dapui_config"] = function()
				dapui.close()
			end
			dap.listeners.before.event_exited["dapui_config"] = function()
				dapui.close()
			end

			-- C/C++/Rust debugger: CodeLLDB
			local codelldb = vim.fn.exepath("codelldb")
			if codelldb ~= "" and vim.fn.executable(codelldb) == 1 then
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
					return vim.split(args, "%s+", { trimempty = true })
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

				dap.configurations.rust = vim.deepcopy(dap.configurations.cpp)
				dap.configurations.rust[1].name = "Launch Rust executable"
			end

			--keymaps
			local map = vim.keymap.set

			-- brreakpoints
			map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
			map("n", "<leader>dB", function()
				dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
			end, { desc = "Conditional breakpoint" })
			map("n", "<leader>dL", function()
				dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
			end, { desc = "Log point breakpoint" })
			map("n", "<leader>dx", dap.clear_breakpoints, { desc = "Clear all breakpoints" })

			-- execution
			map("n", "<leader>dc", dap.continue, { desc = "Continue / Start" })
			map("n", "<leader>di", dap.step_into, { desc = "Step into" })
			map("n", "<leader>do", dap.step_over, { desc = "Step over" })
			map("n", "<leader>du", dap.step_out, { desc = "Step out" })
			map("n", "<leader>dg", dap.run_to_cursor, { desc = "Run to cursor" })
			map("n", "<leader>dr", dap.restart, { desc = "Restart debugging" })
			map("n", "<leader>dt", dap.terminate, { desc = "Terminate debugging" })
			map("n", "<leader>dl", dap.run_last, { desc = "Run last debug config" })

			-- inspection, UI
			map("n", "<leader>dv", dapui.toggle, { desc = "Toggle debugger UI" })
			map({ "n", "v" }, "<leader>de", dapui.eval, { desc = "Evaluate expression" })
			map("n", "<leader>dR", dap.repl.toggle, { desc = "Toggle debugger REPL" })
			map("n", "<leader>dh", function()
				require("dap.ui.widgets").hover()
			end, { desc = "Hover variable value" })
			map("n", "<leader>ds", function()
				local widgets = require("dap.ui.widgets")
				widgets.centered_float(widgets.scopes)
			end, { desc = "Inspect scopes float" })
		end,
	},

	-- Python
	{
		"mfussenegger/nvim-dap-python",
		ft = "python",
		dependencies = { "mfussenegger/nvim-dap" },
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
		dependencies = { "mfussenegger/nvim-dap" },
		config = function()
			require("dap-go").setup()
		end,
	},
}
