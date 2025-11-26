return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",             -- keep parsers fresh
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      ensure_installed = { "lua", "python", "javascript", "markdown", "markdown_inline", "bash", "json", "yaml" },
      highlight = { enable = true },
      indent = { enable = true },
      incremental_selection = { enable = true },
    },
    config = function(_, opts)
      require("nvim-treesitter.configs").setup(opts)
    end,
  },
}

