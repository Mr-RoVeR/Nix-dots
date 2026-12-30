return {
	"folke/trouble.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons", "folke/todo-comments.nvim" },
	opts = { focus = true },
	cmd = "Trouble",
	keys = {
		{ "<leader>cdw", "<cmd>Trouble diagnostics toggle<CR>", desc = "Workspace diagnostics (Trouble)" },
		{ "<leader>cdd", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Document diagnostics (Trouble)" },
		{ "<leader>cdq", "<cmd>Trouble quickfix toggle<CR>", desc = "Quickfix list (Trouble)" },
		{ "<leader>cdL", "<cmd>Trouble loclist toggle<CR>", desc = "Location list (Trouble)" },
		{ "<leader>cdt", "<cmd>Trouble todo toggle<CR>", desc = "TODOs (Trouble)" },
	},
}
