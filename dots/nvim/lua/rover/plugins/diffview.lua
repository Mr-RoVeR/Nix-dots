return {
	"sindrets/diffview.nvim",
	cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
	opts = {},
	keys = {
		{ "<leader>gv", "<cmd>DiffviewOpen<CR>", desc = "Open Git Diffview" },
		{ "<leader>gV", "<cmd>DiffviewClose<CR>", desc = "Close Git Diffview" },
		{ "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "Current file git history" },
		{ "<leader>gH", "<cmd>DiffviewFileHistory<CR>", desc = "Repo git history" },
	},
}
