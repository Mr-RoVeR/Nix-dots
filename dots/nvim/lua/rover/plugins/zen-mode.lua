return {
	{
		"folke/zen-mode.nvim",
		cmd = "ZenMode",
		opts = {
			window = {
				width = 110,
				options = {
					signcolumn = "no",
					number = false,
					relativenumber = false,
				},
			},
		},
		keys = {
			{ "<leader>uz", "<cmd>ZenMode<CR>", desc = "Toggle Zen Mode" },
		},
	},
	{
		"folke/twilight.nvim",
		cmd = "Twilight",
		opts = {},
		keys = {
			{ "<leader>uT", "<cmd>Twilight<CR>", desc = "Toggle Twilight dim" },
		},
	},
}
