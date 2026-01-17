
local map = vim.keymap.set
local opts = { silent = true, noremap = true }

-- VS Code-like navigation
map("n", "<C-p>", "<cmd>Telescope find_files<cr>", opts)   -- Ctrl+P: files
map("n", "<C-f>", "<cmd>Telescope live_grep<cr>", opts)    -- Ctrl+F: project search
map("n", "<C-b>", "<cmd>Neotree toggle<cr>", opts)         -- Ctrl+B: explorer
map("n", "<leader>e", "<cmd>Neotree reveal<cr>", opts)     -- reveal current file

-- Convenience
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", opts)
map("n", "<leader>fr", "<cmd>Telescope oldfiles<cr>", opts)

-- LSP navigation (works once LSP attaches)
map("n", "gd", vim.lsp.buf.definition, opts)
map("n", "gr", vim.lsp.buf.references, opts)
map("n", "K", vim.lsp.buf.hover, opts)
map("n", "<leader>rn", vim.lsp.buf.rename, opts)
map("n", "<leader>ca", vim.lsp.buf.code_action, opts)

map("n", "<leader>uT", function()
  require("telescope.builtin").colorscheme({ enable_preview = true })
end, { desc = "Pick colorscheme (preview)" })

-- Normal and sudo mode command
vim.api.nvim_create_user_command("W", function()
  vim.cmd("write !sudo tee % >/dev/null")
end, {})

