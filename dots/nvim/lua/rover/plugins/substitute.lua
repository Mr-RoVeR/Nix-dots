return {
	"gbprod/substitute.nvim",

	event = "VeryLazy",

	config = function()
		local substitute = require("substitute")
		local exchange = require("substitute.exchange")
		local map = vim.keymap.set

		-- Initialize plugin
		substitute.setup({
			highlight_substituted_text = {
				enabled = true,
				timer = 500,
			},
		})

		-- Replace using a motion
		map("n", "<leader>vp", substitute.operator, {
			desc = "Replace with yanked text",
		})

		-- Replace entire line
		map("n", "<leader>vl", substitute.line, {
			desc = "Replace entire line",
		})

		-- Replace to end of line
		map("n", "<leader>ve", substitute.eol, {
			desc = "Replace to end of line",
		})

		-- Replace visual selection
		map("x", "<leader>vp", substitute.visual, {
			desc = "Replace selection",
		})

		-- Exchange two text objects
		map("n", "<leader>vx", exchange.operator, {
			desc = "Exchange text objects",
		})

		map("n", "<leader>vxx", exchange.line, {
			desc = "Exchange lines",
		})

		map("x", "<leader>vx", exchange.visual, {
			desc = "Exchange visual selection",
		})
	end,
}
