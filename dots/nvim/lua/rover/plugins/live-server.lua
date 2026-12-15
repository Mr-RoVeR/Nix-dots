return {
	"barrett-ruth/live-server.nvim",
	cmd = { "LiveServerStart", "LiveServerStop" },
	keys = {
		{ "<leader>tL", "<cmd>LiveServerStart<CR>", desc = "Start live-server.nvim" },
	},
	config = function()
		require("live-server").setup({
			port = 5500,
			browser = "brave",
		})
	end,
}
