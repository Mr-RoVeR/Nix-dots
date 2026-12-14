vim.g.mapleader = " "

local map = vim.keymap.set

map("n", "<leader>q", "<cmd>q<CR>", {
	silent = true,
	desc = "Quit window",
})

map("n", "<leader>fs", "<cmd>w<CR>", {
	silent = true,
	desc = "Save file",
})

map("n", "<leader>ls", function()
	vim.cmd("12split")
	vim.cmd("terminal livs")
	vim.cmd("startinsert")
end, {
	silent = true,
	desc = "Start live server",
})

map("n", "<leader>lS", "<cmd>LiveServerStop<CR>", {
	silent = true,
	desc = "Stop live server",
})

map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

map("n", "<C-i>", "<C-d>zz")
map("n", "<C-o>", "<C-u>zz")

map("x", "<leader>p", [["_dP]], {
	desc = "Paste without overwriting register",
})

map({ "n", "v" }, "<leader>y", [["+y]], {
	silent = true,
	desc = "Yank to system clipboard",
})

map("n", "<leader>Y", [["+Y]], {
	silent = true,
	desc = "Yank line to system clipboard",
})

map({ "n", "x" }, "<leader>k", [["_d]], {
	silent = true,
	desc = "Delete without yanking",
})

map("n", "<leader>sr", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], {
	silent = true,
	desc = "Replace word in file",
})

-- Windows
map("n", "<leader>wv", "<C-w>v", {
	desc = "Split vertically",
})

map("n", "<leader>wh", "<C-w>s", {
	desc = "Split horizontally",
})

map("n", "<leader>we", "<C-w>=", {
	desc = "Equalize window sizes",
})

map("n", "<leader>wx", "<cmd>close<CR>", {
	desc = "Close current split",
})

-- Tabs
map("n", "<leader>to", "<cmd>tabnew<CR>", {
	desc = "Open new tab",
})

map("n", "<leader>tx", "<cmd>tabclose<CR>", {
	desc = "Close current tab",
})

map("n", "<leader>tn", "<cmd>tabnext<CR>", {
	desc = "Next tab",
})

map("n", "<leader>tp", "<cmd>tabprevious<CR>", {
	desc = "Previous tab",
})

map("n", "<leader>tf", "<cmd>tabnew %<CR>", {
	desc = "Open current buffer in new tab",
})
