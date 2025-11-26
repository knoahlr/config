
-- nvim/lua/core/markdown_keymaps.lua
local M = {}

function M.setup()
  local map = vim.keymap.set
  local aug = vim.api.nvim_create_augroup("CoreMarkdownKeymaps", { clear = true })

  vim.api.nvim_create_autocmd("FileType", {
    group = aug,
    pattern = "markdown",
    callback = function(ev)
      -- Buffer-local niceties
      vim.opt_local.conceallevel = 2
      vim.opt_local.concealcursor = "nc"
      vim.opt_local.wrap = true
      vim.opt_local.linebreak = true

      local function BO(desc)
        return { buffer = ev.buf, silent = true, desc = desc }
      end

      -- In-buffer rendering (render-markdown.nvim)
      map("n", "<leader>mr", function()
        local ok, rm = pcall(require, "render-markdown")
        if ok then
          rm.toggle()
        else
          vim.notify("render-markdown.nvim not available", vim.log.levels.WARN)
        end
      end, BO("Toggle Markdown render (in-buffer)"))

      -- Browser preview (iamcco/markdown-preview.nvim)
      map("n", "<leader>mp", function()
        vim.cmd("MarkdownPreviewToggle")
      end, BO("Markdown preview (browser)"))

      -- Terminal preview (ellisonleao/glow.nvim + glow CLI)
      map("n", "<leader>mg", function()
        vim.cmd("Glow")
      end, BO("Markdown preview (terminal)"))

      -- New Markdown scratch
      map("n", "<leader>mn", function()
        vim.cmd("enew")
        vim.bo.filetype = "markdown"
        vim.cmd("file scratch.md")
      end, BO("New Markdown scratch buffer"))

      -- Jump between headings
      map("n", "]h", "/\\v^#{1,6}\\s<CR>", BO("Next heading"))
      map("n", "[h", "?\\v^#{1,6}\\s<CR>", BO("Prev heading"))

      -- Quick exports with pandoc (requires pandoc)
      map("n", "<leader>mh",
        [[:!pandoc "%:p" -s -o "%:p:r".html<CR>]],
        BO("Export to HTML (pandoc)"))
      map("n", "<leader>mP",
        [[:!pandoc "%:p" -o "%:p:r".pdf --pdf-engine=xelatex<CR>]],
        BO("Export to PDF (pandoc)"))
    end,
  })
end

return M

