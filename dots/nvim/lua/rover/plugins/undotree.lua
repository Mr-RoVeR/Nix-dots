return {
	"mbbill/undotree",

	init = function()
		vim.opt.undofile = true
	end,

	config = function()
		vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle, { desc = "Undo Tree" })
	end,
}
