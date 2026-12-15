return {
	"MagicDuck/grug-far.nvim",
	cmd = "GrugFar",
	opts = {},
	keys = {
		{
			"<leader>sR",
			function()
				require("grug-far").open()
			end,
			desc = "Project search & replace (GrugFar)",
		},
		{
			"<leader>sW",
			function()
				require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } })
			end,
			desc = "Project replace word under cursor",
		},
	},
}
