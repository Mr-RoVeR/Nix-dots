return {
	{
		"rebelot/kanagawa.nvim",

		priority = 1000,

		opts = {
			compile = false,

			transparent = false,
			dimInactive = false,
			terminalColors = true,

			theme = "wave",

			background = {
				dark = "dragon",
				light = "lotus",
			},

			commentStyle = {
				italic = true,
			},

			keywordStyle = {
				italic = false,
			},

			statementStyle = {
				bold = false,
			},
		},

		config = function(_, opts)
			require("kanagawa").setup(opts)
			vim.cmd.colorscheme("kanagawa-wave")
		end,
	},
}
