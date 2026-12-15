return {
	"cbochs/grapple.nvim",
	event = "VeryLazy",

	config = function()
		local grapple = require("grapple")
		local map = vim.keymap.set

		map("n", "<leader>ba", grapple.toggle, { desc = "Toggle file bookmark" })
		map("n", "<leader>bm", grapple.toggle_tags, { desc = "Show bookmarks menu" })

		for i = 1, 5 do
			local index = i
			map("n", "<leader>b" .. index, function()
				grapple.select({ index = index })
			end, { desc = "Jump to bookmark " .. index })
		end

		map("n", "<leader>bn", function()
			grapple.cycle_tags("next")
		end, { desc = "Next bookmark" })

		map("n", "<leader>bN", function()
			grapple.cycle_tags("prev")
		end, { desc = "Previous bookmark" })
	end,
}
