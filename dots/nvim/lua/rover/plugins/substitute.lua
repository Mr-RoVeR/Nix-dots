return {
	"gbprod/substitute.nvim",
	event = "VeryLazy",

	config = function()
		local substitute = require("substitute")
		local exchange = require("substitute.exchange")
		local map = vim.keymap.set

		substitute.setup({
			highlight_substituted_text = {
				enabled = true,
				timer = 500,
			},
		})

		map("n", "<leader>sp", substitute.operator, { desc = "Substitute with register (motion)" })
		map("n", "<leader>sl", substitute.line, { desc = "Substitute entire line" })
		map("n", "<leader>se", substitute.eol, { desc = "Substitute to end of line" })
		map("x", "<leader>sp", substitute.visual, { desc = "Substitute visual selection" })

		map("n", "<leader>sx", exchange.operator, { desc = "Exchange text objects" })
		map("n", "<leader>sX", exchange.line, { desc = "Exchange lines" })
		map("x", "<leader>sx", exchange.visual, { desc = "Exchange visual selection" })
	end,
}
