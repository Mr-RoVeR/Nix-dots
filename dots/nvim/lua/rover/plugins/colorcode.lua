return {
	"brenoprata10/nvim-highlight-colors",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		render = "background",
		virtual_symbol_position = "inline",
		enable_hex = true,
		enable_rgb = true,
		enable_hsl = true,
	},
	keys = {
		{ "<leader>ul", "<cmd>HighlightColors Toggle<CR>", desc = "Toggle color highlights" },
	},
}
