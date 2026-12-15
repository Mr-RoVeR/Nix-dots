return {
	"stevearc/oil.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	cmd = "Oil",
	keys = {
		{ "<leader>fo", "<cmd>Oil<CR>", desc = "Open parent dir (Oil / Dired)" },
		{ "<leader>fO", "<cmd>Oil --float<CR>", desc = "Open Oil in floating window" },
	},
	opts = {
		default_file_explorer = false,
		delete_to_trash = true,
		view_options = {
			show_hidden = true,
		},
		float = {
			padding = 2,
			border = "rounded",
		},
	},
}
