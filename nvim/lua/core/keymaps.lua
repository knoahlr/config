-- Set leader keys
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- allow :w!! to write with sudo when needed
vim.keymap.set('c', 'w!!', 'w !sudo tee % > /dev/null', { noremap = true, silent = true })

require("core.markdown").setup()

