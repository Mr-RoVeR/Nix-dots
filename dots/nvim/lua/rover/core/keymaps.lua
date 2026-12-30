vim.g.mapleader = " "
vim.g.maplocalleader = " "

local map = vim.keymap.set
-- General/Editing Motions
map("v", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selection up" })

map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next search match (centered)" })
map("n", "N", "Nzzzv", { desc = "Previous search match (centered)" })

-- visual mode indenting
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

-- Buffers
map("n", "<leader>bd", "<cmd>bdelete<CR>", { silent = true, desc = "Delete current buffer" })
map("n", "<leader>bD", "<cmd>bdelete!<CR>", { silent = true, desc = "Force delete buffer" })
map("n", "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", { silent = true, desc = "Close other buffers" })
map("n", "<leader>bp", "<cmd>BufferLineTogglePin<CR>", { silent = true, desc = "Pin/unpin buffer" })
map("n", "<leader>bP", "<cmd>BufferLinePick<CR>", { silent = true, desc = "Pick buffer" })
map("n", "<leader>bl", "<cmd>BufferLineCloseLeft<CR>", { silent = true, desc = "Close buffers to left" })
map("n", "<leader>br", "<cmd>BufferLineCloseRight<CR>", { silent = true, desc = "Close buffers to right" })

-- Files
map("n", "<leader>fs", "<cmd>w<CR>", { silent = true, desc = "Save file" })
map("n", "<leader>fS", "<cmd>wa<CR>", { silent = true, desc = "Save all files" })
map("n", "<leader>fn", "<cmd>ene<CR>", { silent = true, desc = "New empty file" })

map("n", "<leader>fy", function()
	local path = vim.fn.expand("%:.")
	if path == "" then
		vim.notify("No file path to copy", vim.log.levels.WARN)
		return
	end
	vim.fn.setreg("+", path)
	vim.notify("Copied relative path: " .. path, vim.log.levels.INFO)
end, { desc = "Copy relative file path" })

map("n", "<leader>fY", function()
	local path = vim.fn.expand("%:p")
	if path == "" then
		vim.notify("No file path to copy", vim.log.levels.WARN)
		return
	end
	vim.fn.setreg("+", path)
	vim.notify("Copied absolute path: " .. path, vim.log.levels.INFO)
end, { desc = "Copy absolute file path" })

map("n", "<leader>fd", function()
	local path = vim.fn.expand("%:p")
	if path == "" then
		vim.notify("Current buffer is not a file on disk", vim.log.levels.WARN)
		return
	end
	local choice = vim.fn.confirm("Delete file?\n" .. path, "&Yes\n&No", 2)
	if choice == 1 then
		vim.fn.delete(path)
		vim.cmd("bdelete!")
		vim.notify("Deleted: " .. path, vim.log.levels.INFO)
	end
end, { desc = "Delete current file" })

-- Help
map("n", "<leader>hL", "<cmd>Lazy<CR>", { desc = "Open Lazy plugin manager" })
map("n", "<leader>hM", "<cmd>Mason<CR>", { desc = "Open Mason" })
map("n", "<leader>hC", "<cmd>checkhealth<CR>", { desc = "Run checkhealth" })

-- Registers/ Yank
map({ "n", "v" }, "<leader>ry", [["+y]], { silent = true, desc = "Yank to system clipboard" })
map("n", "<leader>rY", [["+Y]], { silent = true, desc = "Yank line to system clipboard" })
map("x", "<leader>rp", [["_dP]], { desc = "Paste without overwriting register" })
map({ "n", "x" }, "<leader>rd", [["_d]], { silent = true, desc = "Delete without yanking" })

map("n", "<leader>rw", function()
	local view = vim.fn.winsaveview()
	vim.cmd([[%s/\s\+$//e]])
	vim.fn.winrestview(view)
	vim.notify("Stripped trailing whitespace", vim.log.levels.INFO)
end, { desc = "Strip trailing whitespace" })

-- Search and Replace
map("n", "<leader>sr", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], {
	desc = "Replace word under cursor in file",
})
map("n", "<leader>sc", "<cmd>nohlsearch<CR>", { silent = true, desc = "Clear search highlights" })

-- Terminal and Tools
map("n", "<leader>tl", function()
	vim.cmd("12split")
	vim.cmd("terminal fish -c livs")
	vim.cmd("startinsert")
end, { silent = true, desc = "Start live server (livs)" })

map("n", "<leader>tx", "<cmd>LiveServerStop<CR>", { silent = true, desc = "Stop live server" })

map("n", "<leader>ts", function()
	vim.cmd("vnew")
	vim.bo.buftype = "nofile"
	vim.bo.bufhidden = "hide"
	vim.bo.swapfile = false
	vim.bo.filetype = "markdown"
	vim.notify("Opened scratch buffer", vim.log.levels.INFO)
end, { desc = "Open scratch buffer" })

-- ui and appearance etc
map("n", "<leader>uw", "<cmd>set wrap!<CR>", { silent = true, desc = "Toggle line wrap" })
map("n", "<leader>un", "<cmd>set relativenumber!<CR>", { silent = true, desc = "Toggle relative numbers" })
map("n", "<leader>us", "<cmd>set spell!<CR>", { silent = true, desc = "Toggle spell check" })

map("n", "<leader>ud", function()
	local enabled = vim.diagnostic.is_enabled()
	vim.diagnostic.enable(not enabled)
	vim.notify("Diagnostics " .. (enabled and "disabled" or "enabled"), vim.log.levels.INFO)
end, { desc = "Toggle diagnostics" })

map("n", "<leader>uh", function()
	local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
	vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
	vim.notify("Inlay hints " .. (enabled and "disabled" or "enabled"), vim.log.levels.INFO)
end, { desc = "Toggle LSP inlay hints" })

-- workspace- windows, tabs, quit etc
map("n", "<leader>wv", "<C-w>v", { desc = "Split vertically" })
map("n", "<leader>wh", "<C-w>s", { desc = "Split horizontally" })
map("n", "<leader>we", "<C-w>=", { desc = "Equalize splits" })
map("n", "<leader>wx", "<cmd>close<CR>", { desc = "Close current split" })
map("n", "<leader>wq", "<cmd>q<CR>", { silent = true, desc = "Quit window" })
map("n", "<leader>wQ", "<cmd>qa<CR>", { silent = true, desc = "Quit all" })

-- tabs
map("n", "<leader>wto", "<cmd>tabnew<CR>", { desc = "Open new tab" })
map("n", "<leader>wtx", "<cmd>tabclose<CR>", { desc = "Close current tab" })
map("n", "<leader>wtn", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<leader>wtp", "<cmd>tabprevious<CR>", { desc = "Previous tab" })
map("n", "<leader>wtf", "<cmd>tabnew %<CR>", { desc = "Open current buffer in new tab" })
