-- ~/.config/nvim/lua/plugins/markdown.lua
return {
  {
    "MeanderingProgrammer/markdown.nvim",
    name = "render-markdown",             -- so you can require("render-markdown")
    ft = { "markdown" },                  -- lazy-load on MD files
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",      -- optional, for nice icons
    },
    opts = {
      -- minimal good defaults (tweak to taste)
      heading = { icons = { "▌","▌","▌","▌","▌","▌" } }, -- Nerd Font recommended
      bullet  = { icons = { "•","◦","▪" } },
      checkbox = { enabled = true },      -- [ ] [x] prettified
      code = { sign = false },            -- cleaner gutters for code blocks
    },
    init = function()
      -- handy toggle
      vim.keymap.set("n", "<leader>mr", function()
        require("render-markdown").toggle()
      end, { desc = "Toggle Markdown render" })
    end,
  },
}

