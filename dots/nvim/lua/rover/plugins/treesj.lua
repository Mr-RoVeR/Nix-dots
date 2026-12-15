return {
	"Wansmer/treesj",
	cmd = { "TSJToggle", "TSJSplit", "TSJJoin" },
	opts = { use_default_keymaps = false },
	keys = {
		{ "<leader>cj", "<cmd>TSJToggle<CR>", desc = "Split/Join code block" },
	},
}
