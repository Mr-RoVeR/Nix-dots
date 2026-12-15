return {
	"rmagatti/auto-session",
	lazy = false,
	opts = {
		auto_restore = false,
		suppressed_dirs = { "~/", "~/Dev/", "~/Downloads", "~/Documents", "~/Desktop/" },
	},
	keys = {
		{ "<leader>wsr", "<cmd>AutoSession restore<CR>", desc = "Restore session for cwd" },
		{ "<leader>wss", "<cmd>AutoSession save<CR>", desc = "Save session for cwd" },
		{ "<leader>wsd", "<cmd>AutoSession delete<CR>", desc = "Delete session for cwd" },
	},
}
