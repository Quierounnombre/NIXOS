local map = vim.keymap.set

vim.g.mapleader = " "

map("i", "jk", "<Esc>")
map({ "i", "n" }, "<C-s>", "<Esc>:update<CR>")

map("n", "<C-e>", function()
	local view = require("nvim-tree.view")
	if view.is_visible() then
		require("nvim-tree.api").tree.close()
	else
		require("nvim-tree.api").tree.toggle()
	end
end)

local term_bufnr = -1

local function toggle_terminal()
	if term_bufnr ~= -1 and vim.fn.bufexists(term_bufnr) == 1 then
		local win = vim.fn.bufwinnr(term_bufnr)
		if win ~= -1 then
			vim.cmd(win .. "wincmd c")
			return
		end
	end
	vim.cmd("botright split | resize 30")
	if term_bufnr == -1 or vim.fn.bufexists(term_bufnr) == 0 then
		vim.cmd("terminal")
		term_bufnr = vim.api.nvim_get_current_buf()
	else
		vim.cmd("buffer " .. term_bufnr)
	end
	vim.cmd("startinsert")
end

map("n", "<char-241>", toggle_terminal)
map("t", "<char-241>", function() vim.cmd("stopinsert"); toggle_terminal() end)
map("t", "<Esc>",      function() vim.cmd("stopinsert"); toggle_terminal() end)

vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		if vim.bo.buftype ~= "" then return end
		vim.schedule(function() vim.cmd("RenderMarkdown preview") end)
	end,
})

vim.keymap.set("n", "t", function()
	local node = api.tree.get_node_under_cursor()
	if node and node.absolute_path and node.absolute_path:match("%.pdf$") then
		vim.ui.open(node.absolute_path)
	else
		api.node.open.tab()
	end
end, { buffer = bufnr, nowait = true })
