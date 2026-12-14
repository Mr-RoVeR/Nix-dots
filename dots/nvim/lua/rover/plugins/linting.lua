return {
	"mfussenegger/nvim-lint",

	event = { "BufReadPre", "BufNewFile" },

	config = function()
		local lint = require("lint")
		lint.linters_by_ft = {
			javascript = { "eslint_d" },
			javascriptreact = { "eslint_d" },
			typescript = { "eslint_d" },
			typescriptreact = { "eslint_d" },
			svelte = { "eslint_d" },
		}
		local lint_group = vim.api.nvim_create_augroup("UserLint", { clear = true })

		vim.api.nvim_create_autocmd({
			"BufWritePost",
			"InsertLeave",
		}, {
			group = lint_group,

			callback = function(ev)
				local buf = ev.buf

				if vim.bo[buf].buftype ~= "" then
					return
				end

				lint.try_lint()
			end,
		})
		vim.keymap.set("n", "<leader>cl", function()
			lint.try_lint()
		end, {
			desc = "Lint current file",
		})
	end,
}
