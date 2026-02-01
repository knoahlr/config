
return {
  {
    "williamboman/mason.nvim",
    config = true,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        "lua_ls",
        "pyright",
        "gopls",
        "ts_ls",
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "williamboman/mason-lspconfig.nvim" },
    config = function()
      -- Neovim 0.11+ native LSP config API
      if vim.lsp.config and vim.lsp.enable then
        -- Example: extend lua_ls settings
        vim.lsp.config("lua_ls", {
          settings = {
            Lua = {
              diagnostics = { globals = { "vim" } },
            },
          },
        })

        -- Enable servers (uses their filetypes from the configs)
        vim.lsp.enable({ "lua_ls", "pyright", "gopls", "ts_ls" })
        return
      end

      -- Fallback (older Neovim): legacy lspconfig setup
      local lspconfig = require("lspconfig")
      lspconfig.lua_ls.setup({
        settings = {
          Lua = { diagnostics = { globals = { "vim" } } },
        },
      })
      lspconfig.pyright.setup({})
      lspconfig.gopls.setup({})
      lspconfig.ts_ls.setup({})
    end,
  },
}

