return {
	"kevinhwang91/nvim-ufo",
	event = { "BufReadPre", "BufNewFile" },
	dependencies = { "kevinhwang91/promise-async" },
	opts = {
		provider_selector = function()
			return { "lsp", "indent" }
		end,
	},
	keys = {
		{
			"<leader>czo",
			function()
				require("ufo").openAllFolds()
			end,
			desc = "Open all folds",
		},
		{
			"<leader>czc",
			function()
				require("ufo").closeAllFolds()
			end,
			desc = "Close all folds",
		},
		{
			"<leader>czp",
			function()
				require("ufo").peekFoldedLinesUnderCursor()
			end,
			desc = "Peek folded lines",
		},
	},
}
