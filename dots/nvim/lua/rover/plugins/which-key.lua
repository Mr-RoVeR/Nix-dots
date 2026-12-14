return {
	"folke/which-key.nvim",
	event = "VeryLazy",

	init = function()
		vim.o.timeout = true
		vim.o.timeoutlen = 500
	end,

	opts = {
		preset = "modern",
		delay = 300,
		defer = function(ctx)
			return ctx.operator == "y" or ctx.operator == "d"
		end,

		triggers = {
			{ "<auto>", mode = "nixstc" },
		},

		sort = {
			"local",
			"order",
			"group",
			"alphanum",
			"mod",
		},

		-- Icons and icon colours
		icons = {
			mappings = true,
			colors = true,
		},

		spec = {
			-- CODE
			{
				"<leader>c",
				group = "Code",
				icon = { icon = "󰅩", color = "cyan" },
			},

			-- DIAGNOSTICS
			{
				"<leader>d",
				group = "Diagnostics",
				icon = { icon = "󰒡", color = "red" },
			},

			-- EXPLORER
			{
				"<leader>e",
				group = "File Explorer",
				icon = { icon = "󰙅", color = "green" },
			},

			-- FIND
			{
				"<leader>f",
				group = "Find",
				icon = { icon = "󰍉", color = "yellow" },
			},

			-- LIVE SERVER
			{
				"<leader>l",
				group = "Live Server",
				icon = { icon = "󰖟", color = "green" },
			},

			-- TEXTOBJECT NAVIGATION
			{
				"<leader>n",
				group = "Swap Next Textobject",
				icon = { icon = "󰒭", color = "cyan" },
			},

			{
				"<leader>p",
				group = "Swap Previous Textobject",
				icon = { icon = "󰒮", color = "blue" },
			},

			-- OPEN / TERMINAL
			{
				"<leader>o",
				group = "Open",
				icon = { icon = "󰆍", color = "azure" },
			},

			-- REFACTOR
			{
				"<leader>r",
				group = "Refactor / LSP",
				icon = { icon = "󰓕", color = "purple" },
			},

			-- SEARCH
			{
				"<leader>s",
				group = "Search",
				icon = { icon = "󰍉", color = "yellow" },
			},

			-- TABS
			{
				"<leader>t",
				group = "Tabs",
				icon = { icon = "󰓩", color = "cyan" },
			},

			-- WINDOWS
			{
				"<leader>w",
				group = "Windows",
				icon = { icon = "󰖲", color = "blue" },
			},

			-- TROUBLE
			{
				"<leader>x",
				group = "Trouble",
				icon = { icon = "󰅚", color = "orange" },
			},

			-- GIT
			{
				"<leader>g",
				group = "Git",
				icon = { icon = "", color = "orange" },
			},

			-- BOOKMARKS
			{
				"<leader>h",
				group = "Bookmarks",
				icon = { icon = "󰃃", color = "purple" },
			},

			-- UNDO
			{
				"<leader>u",
				desc = "Toggle Undo Tree",
				icon = { icon = "󰋚", color = "purple" },
			},

			-- DEBUGGER
			{
				"<leader>b",
				group = "Debugger",
				icon = { icon = "󰃤", color = "red" },
			},
		},
	},
}
