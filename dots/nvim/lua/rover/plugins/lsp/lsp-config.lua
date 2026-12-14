return {
	"neovim/nvim-lspconfig",

	event = { "BufReadPre", "BufNewFile" },

	dependencies = {
		"hrsh7th/cmp-nvim-lsp",
		{
			"antosha417/nvim-lsp-file-operations",
			config = true,
		},
	},

	config = function()
		local capabilities = require("cmp_nvim_lsp").default_capabilities()

		-- Shared capabilities for all servers.
		vim.lsp.config("*", {
			capabilities = capabilities,
		})

		-- Lua language server.
		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					diagnostics = {
						globals = { "vim" },
					},
					completion = {
						callSnippet = "Replace",
					},
				},
			},
		})

		-- Hide diagnostic signs, preserving the rest of diagnostics.
		vim.diagnostic.config({
			signs = false,
		})

		-- Buffer-local LSP mappings.
		local group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true })

		vim.api.nvim_create_autocmd("LspAttach", {
			group = group,

			callback = function(ev)
				local buf = ev.buf

				local function map(lhs, rhs, desc)
					vim.keymap.set("n", lhs, rhs, {
						buffer = buf,
						silent = true,
						desc = desc,
					})
				end

				-- Navigation
				map("gR", "<cmd>Telescope lsp_references<CR>", "Show LSP references")

				map("gD", vim.lsp.buf.declaration, "Go to declaration")

				map("gd", "<cmd>Telescope lsp_definitions<CR>", "Go to definition")

				map("gi", "<cmd>Telescope lsp_implementations<CR>", "Go to implementation")

				map("gt", "<cmd>Telescope lsp_type_definitions<CR>", "Go to type definition")

				map("K", vim.lsp.buf.hover, "Show documentation")

				-- Code actions
				map("<leader>ca", vim.lsp.buf.code_action, "Code actions")

				map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")

				map("<leader>rs", "<cmd>LspRestart<CR>", "Restart LSP")

				-- Diagnostics
				map("<leader>dl", vim.diagnostic.open_float, "Show line diagnostics")

				map("<leader>db", "<cmd>Telescope diagnostics bufnr=0<CR>", "Show buffer diagnostics")

				map("[d", function()
					vim.diagnostic.jump({ count = -1 })
				end, "Previous diagnostic")

				map("]d", function()
					vim.diagnostic.jump({ count = 1 })
				end, "Next diagnostic")
			end,
		})

		-- language servers.
		vim.lsp.enable({
			"lua_ls",
			"nixd",
			"bashls",

			"jsonls",
			"yamlls",
			"html",
			"cssls",

			"basedpyright",
			"ruff",

			"ts_ls",
			"svelte",

			"clangd",
			"rust_analyzer",
			"gopls",
		})
	end,
}
