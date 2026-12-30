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

		capabilities.textDocument.foldingRange = {
			dynamicRegistration = false,
			lineFoldingOnly = true,
		}

		-- shared capabilities for all servers
		vim.lsp.config("*", {
			capabilities = capabilities,
		})

		-- Lua
		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					diagnostics = { globals = { "vim" } },
					completion = { callSnippet = "Replace" },
				},
			},
		})

		-- Nix
		vim.lsp.config("nixd", {
			settings = {
				nixd = {
					formatting = { command = { "nixfmt" } },
				},
			},
		})

		-- Rust
		vim.lsp.config("rust_analyzer", {
			settings = {
				["rust-analyzer"] = {
					cargo = { allFeatures = true },
					check = { command = "clippy" },
				},
			},
		})

		-- Go
		vim.lsp.config("gopls", {
			settings = {
				gopls = {
					analyses = { unusedparams = true },
					staticcheck = true,
				},
			},
		})

		vim.diagnostic.config({
			signs = false,
			severity_sort = true,
			float = { border = "rounded" },
		})

		-- buffer local lsp mappings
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

				-- Code actions & LSP
				map("<leader>ca", vim.lsp.buf.code_action, "Code actions")
				map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
				map("<leader>cR", "<cmd>lsp restart<CR>", "Restart LSP")
				map("<leader>ci", "<cmd>checkhealth vim.lsp<CR>", "LSP info")

				-- code Diagnostics
				map("<leader>cdl", vim.diagnostic.open_float, "Line diagnostics float")
				map("<leader>cdb", "<cmd>Telescope diagnostics bufnr=0<CR>", "Buffer diagnostics (Telescope)")

				map("[d", function()
					vim.diagnostic.jump({ count = -1 })
				end, "Previous diagnostic")

				map("]d", function()
					vim.diagnostic.jump({ count = 1 })
				end, "Next diagnostic")
			end,
		})

		-- Language servers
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
