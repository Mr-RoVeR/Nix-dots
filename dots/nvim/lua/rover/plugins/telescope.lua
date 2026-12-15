return {
	"nvim-telescope/telescope.nvim",
	tag = "v0.2.1",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		"nvim-tree/nvim-web-devicons",
		"folke/todo-comments.nvim",
	},
	config = function()
		local telescope = require("telescope")
		local actions = require("telescope.actions")
		local transform_mod = require("telescope.actions.mt").transform_mod

		local trouble = require("trouble")
		local trouble_telescope = require("trouble.sources.telescope")
		local custom_actions = transform_mod({
			open_trouble_qflist = function()
				trouble.toggle("quickfix")
			end,
		})

		telescope.setup({
			defaults = {
				path_display = { "smart" },
				mappings = {
					i = {
						["<C-k>"] = actions.move_selection_previous,
						["<C-j>"] = actions.move_selection_next,
						["<C-q>"] = actions.send_selected_to_qflist + custom_actions.open_trouble_qflist,
						["<C-t>"] = trouble_telescope.open,
					},
				},
			},
		})

		pcall(telescope.load_extension, "fzf")

		local map = vim.keymap.set

		-- files
		map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files in cwd" })
		map(
			"n",
			"<leader>fF",
			"<cmd>Telescope find_files hidden=true no_ignore=true<CR>",
			{ desc = "Find all files (incl. hidden)" }
		)
		map("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>", { desc = "Find recent files" })
		map("n", "<leader>fp", function()
			require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
		end, { desc = "Browse Neovim config files" })

		-- buffers
		map("n", "<leader>bb", "<cmd>Telescope buffers<CR>", { desc = "Find open buffers" })

		-- Git
		map("n", "<leader>gc", "<cmd>Telescope git_commits<CR>", { desc = "Browse git commits" })
		map("n", "<leader>gt", "<cmd>Telescope git_status<CR>", { desc = "Git status picker" })

		-- Help
		map("n", "<leader>hh", "<cmd>Telescope help_tags<CR>", { desc = "Search help tags" })
		map("n", "<leader>hk", "<cmd>Telescope keymaps<CR>", { desc = "Search keymaps" })
		map("n", "<leader>hc", "<cmd>Telescope commands<CR>", { desc = "Search commands" })
		map("n", "<leader>hH", "<cmd>Telescope highlights<CR>", { desc = "Search highlight groups" })
		map("n", "<leader>hm", "<cmd>Telescope man_pages<CR>", { desc = "Search man pages" })

		-- registers and Marks
		map("n", "<leader>rr", "<cmd>Telescope registers<CR>", { desc = "Browse registers" })
		map("n", "<leader>rm", "<cmd>Telescope marks<CR>", { desc = "Browse marks" })
		map("n", "<leader>rj", "<cmd>Telescope jumplist<CR>", { desc = "Browse jumplist" })

		-- search
		map("n", "<leader>sg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep in cwd" })
		map("n", "<leader>sw", "<cmd>Telescope grep_string<CR>", { desc = "Search word under cursor" })
		map("n", "<leader>sb", "<cmd>Telescope current_buffer_fuzzy_find<CR>", { desc = "Fuzzy search current buffer" })
		map("n", "<leader>st", "<cmd>TodoTelescope<CR>", { desc = "Search TODOs" })
	end,
}
