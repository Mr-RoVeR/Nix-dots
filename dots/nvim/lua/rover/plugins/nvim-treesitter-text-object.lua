return {
	"nvim-treesitter/nvim-treesitter-textobjects",
	event = { "BufReadPre", "BufNewFile" },

	config = function()
		local select_maps = {
			["a="] = { "@assignment.outer", "Select outer part of an assignment" },
			["i="] = { "@assignment.inner", "Select inner part of an assignment" },
			["l="] = { "@assignment.lhs", "Select left hand side of an assignment" },
			["r="] = { "@assignment.rhs", "Select right hand side of an assignment" },
			["a:"] = { "@property.outer", "Select outer part of an object property" },
			["i:"] = { "@property.inner", "Select inner part of an object property" },
			["l:"] = { "@property.lhs", "Select left part of an object property" },
			["r:"] = { "@property.rhs", "Select right part of an object property" },
			["aa"] = { "@parameter.outer", "Select outer part of a parameter/argument" },
			["ia"] = { "@parameter.inner", "Select inner part of a parameter/argument" },
			["ai"] = { "@conditional.outer", "Select outer part of a conditional" },
			["ii"] = { "@conditional.inner", "Select inner part of a conditional" },
			["al"] = { "@loop.outer", "Select outer part of a loop" },
			["il"] = { "@loop.inner", "Select inner part of a loop" },
			["af"] = { "@call.outer", "Select outer part of a function call" },
			["if"] = { "@call.inner", "Select inner part of a function call" },
			["am"] = { "@function.outer", "Select outer part of a method/function" },
			["im"] = { "@function.inner", "Select inner part of a method/function" },
			["ac"] = { "@class.outer", "Select outer part of a class" },
			["ic"] = { "@class.inner", "Select inner part of a class" },
		}

		local swap_next = {
			["<leader>csa"] = { "@parameter.inner", "Swap next parameter" },
			["<leader>csp"] = { "@property.outer", "Swap next property" },
			["<leader>csm"] = { "@function.outer", "Swap next function" },
		}

		local swap_prev = {
			["<leader>csA"] = { "@parameter.inner", "Swap previous parameter" },
			["<leader>csP"] = { "@property.outer", "Swap previous property" },
			["<leader>csM"] = { "@function.outer", "Swap previous function" },
		}

		local has_legacy, ts_configs = pcall(require, "nvim-treesitter.configs")

		if has_legacy then
			local legacy_select = {}
			for lhs, spec in pairs(select_maps) do
				legacy_select[lhs] = { query = spec[1], desc = spec[2] }
			end

			local legacy_swap_next = {}
			for lhs, spec in pairs(swap_next) do
				legacy_swap_next[lhs] = spec[1]
			end

			local legacy_swap_prev = {}
			for lhs, spec in pairs(swap_prev) do
				legacy_swap_prev[lhs] = spec[1]
			end

			ts_configs.setup({
				textobjects = {
					select = { enable = true, lookahead = true, keymaps = legacy_select },
					swap = { enable = true, swap_next = legacy_swap_next, swap_previous = legacy_swap_prev },
					move = {
						enable = true,
						set_jumps = true,
						goto_next_start = {
							["]f"] = { query = "@call.outer", desc = "Next function call start" },
							["]m"] = { query = "@function.outer", desc = "Next method/function start" },
							["]c"] = { query = "@class.outer", desc = "Next class start" },
							["]i"] = { query = "@conditional.outer", desc = "Next conditional start" },
							["]l"] = { query = "@loop.outer", desc = "Next loop start" },
							["]s"] = { query = "@scope", query_group = "locals", desc = "Next scope" },
							["]z"] = { query = "@fold", query_group = "folds", desc = "Next fold" },
						},
						goto_next_end = {
							["]F"] = { query = "@call.outer", desc = "Next function call end" },
							["]M"] = { query = "@function.outer", desc = "Next method/function end" },
							["]C"] = { query = "@class.outer", desc = "Next class end" },
							["]I"] = { query = "@conditional.outer", desc = "Next conditional end" },
							["]L"] = { query = "@loop.outer", desc = "Next loop end" },
						},
						goto_previous_start = {
							["[f"] = { query = "@call.outer", desc = "Prev function call start" },
							["[m"] = { query = "@function.outer", desc = "Prev method/function start" },
							["[c"] = { query = "@class.outer", desc = "Prev class start" },
							["[i"] = { query = "@conditional.outer", desc = "Prev conditional start" },
							["[l"] = { query = "@loop.outer", desc = "Prev loop start" },
						},
						goto_previous_end = {
							["[F"] = { query = "@call.outer", desc = "Prev function call end" },
							["[M"] = { query = "@function.outer", desc = "Prev method/function end" },
							["[C"] = { query = "@class.outer", desc = "Prev class end" },
							["[I"] = { query = "@conditional.outer", desc = "Prev conditional end" },
							["[L"] = { query = "@loop.outer", desc = "Prev loop end" },
						},
					},
				},
			})
		else
			local ok_to, ts_to = pcall(require, "nvim-treesitter-textobjects")
			if ok_to and ts_to.setup then
				ts_to.setup({ select = { lookahead = true }, move = { set_jumps = true } })
			end

			local ok_sel, sel = pcall(require, "nvim-treesitter-textobjects.select")
			if ok_sel then
				for lhs, spec in pairs(select_maps) do
					vim.keymap.set({ "x", "o" }, lhs, function()
						sel.select_textobject(spec[1], "textobjects")
					end, { desc = spec[2] })
				end
			end

			local ok_swap, swap = pcall(require, "nvim-treesitter-textobjects.swap")
			if ok_swap then
				for lhs, spec in pairs(swap_next) do
					vim.keymap.set("n", lhs, function()
						swap.swap_next(spec[1])
					end, { desc = spec[2] })
				end
				for lhs, spec in pairs(swap_prev) do
					vim.keymap.set("n", lhs, function()
						swap.swap_previous(spec[1])
					end, { desc = spec[2] })
				end
			end

			local ok_move, move = pcall(require, "nvim-treesitter-textobjects.move")
			if ok_move then
				local move_maps = {
					{ "]f", move.goto_next_start, "@call.outer", "textobjects", "Next function call start" },
					{ "]m", move.goto_next_start, "@function.outer", "textobjects", "Next method/function start" },
					{ "]c", move.goto_next_start, "@class.outer", "textobjects", "Next class start" },
					{ "]i", move.goto_next_start, "@conditional.outer", "textobjects", "Next conditional start" },
					{ "]l", move.goto_next_start, "@loop.outer", "textobjects", "Next loop start" },
					{ "]s", move.goto_next_start, "@scope", "locals", "Next scope" },
					{ "]z", move.goto_next_start, "@fold", "folds", "Next fold" },
					{ "]F", move.goto_next_end, "@call.outer", "textobjects", "Next function call end" },
					{ "]M", move.goto_next_end, "@function.outer", "textobjects", "Next method/function end" },
					{ "]C", move.goto_next_end, "@class.outer", "textobjects", "Next class end" },
					{ "]I", move.goto_next_end, "@conditional.outer", "textobjects", "Next conditional end" },
					{ "]L", move.goto_next_end, "@loop.outer", "textobjects", "Next loop end" },
					{ "[f", move.goto_previous_start, "@call.outer", "textobjects", "Prev function call start" },
					{ "[m", move.goto_previous_start, "@function.outer", "textobjects", "Prev method/function start" },
					{ "[c", move.goto_previous_start, "@class.outer", "textobjects", "Prev class start" },
					{ "[i", move.goto_previous_start, "@conditional.outer", "textobjects", "Prev conditional start" },
					{ "[l", move.goto_previous_start, "@loop.outer", "textobjects", "Prev loop start" },
					{ "[F", move.goto_previous_end, "@call.outer", "textobjects", "Prev function call end" },
					{ "[M", move.goto_previous_end, "@function.outer", "textobjects", "Prev method/function end" },
					{ "[C", move.goto_previous_end, "@class.outer", "textobjects", "Prev class end" },
					{ "[I", move.goto_previous_end, "@conditional.outer", "textobjects", "Prev conditional end" },
					{ "[L", move.goto_previous_end, "@loop.outer", "textobjects", "Prev loop end" },
				}
				for _, m in ipairs(move_maps) do
					vim.keymap.set({ "n", "x", "o" }, m[1], function()
						m[2](m[3], m[4])
					end, { desc = m[5] })
				end
			end
		end

		local ok_rep, ts_repeat_move = pcall(require, "nvim-treesitter-textobjects.repeatable_move")
		if not ok_rep then
			ok_rep, ts_repeat_move = pcall(require, "nvim-treesitter.textobjects.repeatable_move")
		end

		if ok_rep then
			vim.keymap.set({ "n", "x", "o" }, ";", ts_repeat_move.repeat_last_move, { desc = "Repeat last move" })
			vim.keymap.set({ "n", "x", "o" }, ",", ts_repeat_move.repeat_last_move_opposite, { desc = "Repeat last move (reverse)" })
			if ts_repeat_move.builtin_f_expr then
				vim.keymap.set({ "n", "x", "o" }, "f", ts_repeat_move.builtin_f_expr, { expr = true })
				vim.keymap.set({ "n", "x", "o" }, "F", ts_repeat_move.builtin_F_expr, { expr = true })
				vim.keymap.set({ "n", "x", "o" }, "t", ts_repeat_move.builtin_t_expr, { expr = true })
				vim.keymap.set({ "n", "x", "o" }, "T", ts_repeat_move.builtin_T_expr, { expr = true })
			end
		end
	end,
}
