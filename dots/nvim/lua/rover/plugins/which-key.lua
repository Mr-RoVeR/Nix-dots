return {
	"folke/which-key.nvim",
	event = "VeryLazy",

	init = function()
		vim.o.timeout = true
		vim.o.timeoutlen = 300
	end,

	keys = {
		{
			"<leader>hb",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Buffer local keymaps",
		},
	},

	opts = {
		preset = "modern",
		delay = 200,

		defer = function(ctx)
			return ctx.operator == "y" or ctx.operator == "d"
		end,

		triggers = {
			{ "<auto>", mode = "nixstc" },
		},

		win = {
			border = "rounded",
			padding = { 1, 2 },
		},

		layout = {
			spacing = 3,
		},

		sort = {
			"local",
			"order",
			"group",
			"alphanum",
			"mod",
		},

		icons = {
			mappings = true,
			colors = true,
		},

		spec = {
			{ "<leader>b", group = "Buffers & Bookmarks", icon = { icon = "󰃃", color = "purple" } },
			{ "<leader>c", group = "Code", icon = { icon = "󰅩", color = "cyan" }, mode = { "n", "v" } },
			{ "<leader>cd", group = "Diagnostics & Trouble", icon = { icon = "󰅚", color = "red" } },
			{ "<leader>cs", group = "Swap Textobjects", icon = { icon = "󰒭", color = "cyan" } },
			{ "<leader>cz", group = "Folds", icon = { icon = "󰘖", color = "blue" } },
			{ "<leader>d", group = "Debug", icon = { icon = "󰃤", color = "red" }, mode = { "n", "v" } },
			{ "<leader>f", group = "Files", icon = { icon = "󰈔", color = "yellow" } },
			{ "<leader>g", group = "Git", icon = { icon = "", color = "orange" }, mode = { "n", "v" } },
			{ "<leader>h", group = "Help & System", icon = { icon = "󰋖", color = "yellow" } },
			{
				"<leader>j",
				group = "Jump (Flash)",
				icon = { icon = "", color = "yellow" },
				mode = { "n", "x", "o" },
			},
			{
				"<leader>r",
				group = "Registers & Yank",
				icon = { icon = "󰆏", color = "green" },
				mode = { "n", "v", "x" },
			},
			{
				"<leader>s",
				group = "Search & Replace",
				icon = { icon = "󰍉", color = "yellow" },
				mode = { "n", "x" },
			},
			{ "<leader>t", group = "Terminal & Tools", icon = { icon = "󰆍", color = "azure" } },
			{ "<leader>u", group = "UI & Appearance", icon = { icon = "󰔡", color = "purple" } },
			{ "<leader>w", group = "Workspace", icon = { icon = "󰖲", color = "blue" } },
			{ "<leader>ws", group = "Sessions", icon = { icon = "󰁯", color = "green" } },
			{ "<leader>wt", group = "Tabs", icon = { icon = "󰓩", color = "cyan" } },

			-- non leader motion and navigation groups
			{ "g", group = "Goto / LSP" },
			{ "[", group = "Previous" },
			{ "]", group = "Next" },
			{ "z", group = "Folds & Spelling" },
		},
	},
}
