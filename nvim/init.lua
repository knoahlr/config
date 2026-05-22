
vim.g.maplocalleader = " "
vim.g.mapleader = " "

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Plugin setup
require("lazy").setup({
	spec = {
		import = 'plugins'
	},
	rocks = {
		enabled = false,
	},
})

-- .md settings
vim.opt.conceallevel = 2         -- prettify emphasis links, etc.
vim.opt.concealcursor = "nc"     -- conceal in normal/command modes

require('nvim-treesitter.configs').setup{
  ensure_installed = { 'markdown', 'markdown_inline' },
  highlight = { enable = true },
}

-- editing settings
vim.opt.number = true
vim.opt.relativenumber = true    -- optional

require("core")
