return {
	"stevearc/aerial.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	cmd = { "AerialToggle", "AerialNavToggle" },
	opts = {
		backends = { "lsp", "treesitter", "markdown" },
		layout = {
			min_width = 28,
			default_direction = "prefer_right",
		},
		show_guides = true,
	},
	keys = {
		{ "<leader>co", "<cmd>AerialToggle!<CR>", desc = "Toggle code outline (Aerial)" },
		{ "<leader>cO", "<cmd>AerialNavToggle<CR>", desc = "Floating symbol nav (Aerial)" },
	},
}
