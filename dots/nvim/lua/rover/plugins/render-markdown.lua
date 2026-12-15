return {
	"MeanderingProgrammer/render-markdown.nvim",
	ft = { "markdown" },
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = {},
	keys = {
		{ "<leader>um", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle Markdown rendering" },
	},
}
