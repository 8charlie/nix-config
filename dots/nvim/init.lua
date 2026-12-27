vim.g.mapleader = " "
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.fn.systemlist("git -C " .. lazypath .. " rev-parse --is-inside-work-tree")[1] == "true") then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

vim.cmd.colorscheme("gruvbox")
vim.api.nvim_set_hl(0, "Normal", { bg = "NONE" }) -- use the terminal's background

-- tabs, 4 columns wide
vim.o.expandtab = false
vim.o.tabstop = 4
vim.o.shiftwidth = 4

vim.o.number = true
vim.o.relativenumber = true
vim.o.ignorecase = true    -- searches ignore case
vim.o.smartcase = true     -- unless they contain a capital letter
vim.o.inccommand = "split" -- preview :s replacements in a split
vim.o.splitbelow = true
vim.o.splitright = true

vim.diagnostic.config({
	virtual_text = {
		prefix = "●",
		source = false,
	},
})

vim.lsp.config("basedpyright", {
	settings = {
		basedpyright = {
			analysis = {
				typeCheckingMode = "standard", -- default "recommended" is too strict
			},
		},
	},
})

vim.lsp.enable({ "lua_ls", "clangd", "nil_ls", "rust_analyzer", "basedpyright", "texlab" })

-- keybinds
local key = vim.keymap.set

key({ 'n', 'v' }, '<leader>y', '"+y')
key({ 'n', 'v' }, '<leader>d', '"+d')
key("n", "<leader>rc", ":%s/<C-r><C-w>//g<Left><Left>") -- replace the word under the cursor
key("n", "<down>", ":resize +2<cr>")                    -- resize windows
key("n", "<up>", ":resize -2<cr>")
key("n", "<right>", ":vertical resize +2<cr>")
key("n", "<left>", ":vertical resize -2<cr>")
key("n", ",h", "<c-w>h") -- switch between windows
key("n", ",j", "<c-w>j")
key("n", ",k", "<c-w>k")
key("n", ",l", "<c-w>l")
key("n", "<TAB>", ":bnext<cr>")                               -- next buffer
key("n", "<S-TAB>", ":bprevious<cr>")                         -- previous buffer
key("n", "<C-d>", "<C-d>zz")                                  -- half a page, then centre the cursor
key("n", "<C-u>", "<C-u>zz")
key("n", "<leader>b", ":lua vim.diagnostic.open_float()<cr>") -- show diagnostics in a floating window
key("n", "<leader>n", ":lua vim.diagnostic.setloclist()<cr>") -- list the buffer's diagnostics

-- plugin binds
key("n", "<leader>g", ":Pick grep_live<cr>")
key("n", "<leader>e", ":lua MiniFiles.open()<cr>")
key("n", "<leader>f", ":Pick files<cr>")
