return {
	"nvim-treesitter/nvim-treesitter-context",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		max_lines = 3,
	},
	keys = {
		{ "<leader>uc", "<cmd>TSContext toggle<CR>", desc = "Toggle sticky code context" },
	},
}
