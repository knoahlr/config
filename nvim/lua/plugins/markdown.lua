return {
  {
    "MeanderingProgrammer/markdown.nvim",
    name = "render-markdown",                 -- lets you require("render-markdown")
    ft = { "markdown" },                      -- load only for .md files
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",         -- optional
    },
    opts = {
      -- put any options you want here, or leave empty
    },
  },
}

