-- ~/.config/nvim/lua/plugins/markdown.lua
return {
  {
    "MeanderingProgrammer/markdown.nvim",
    name = "render-markdown", -- require("render-markdown")
    ft = { "markdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons", -- optional
    },
    opts = {
      heading = { icons = { "▌", "▌", "▌", "▌", "▌", "▌" } },
      bullet = { icons = { "•", "◦", "▪" } },
      checkbox = { enabled = true },
      code = { sign = false },
    },
    keys = {
      {
        "<leader>mr",
        function()
          require("render-markdown").toggle()
        end,
        desc = "Toggle Markdown render",
        ft = "markdown",
      },
    },
  },
}
