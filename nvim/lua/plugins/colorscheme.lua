
return {
  "sainnhe/gruvbox-material",
  priority = 1000,
  config = function()
    vim.o.termguicolors = true

    -- Theme options (only applied when gruvbox-material is active)
    vim.g.gruvbox_material_background = "soft"

    vim.g.gruvbox_material_foreground = "mix"
    vim.g.gruvbox_material_ui_contrast = "low"
    vim.g.gruvbox_material_enable_bold = 1
    vim.g.gruvbox_material_enable_italic = 1
    vim.g.gruvbox_material_disable_terminal_colors = 1

    vim.g.gruvbox_material_colors_override = {
      bg0 = { "#fbf1c7", "230" },
    }


    vim.o.background = "light"

    -- If you want your markdown highlight tweak to apply whenever colorscheme changes:
    vim.api.nvim_create_autocmd("ColorScheme", {
      callback = function()
        local function clear_bg(name)
          if vim.fn.hlexists(name) == 1 then
            vim.api.nvim_set_hl(0, name, { bg = "NONE", ctermbg = "NONE" })
          end
        end
        for _, hl in ipairs({
          "markdownCode", "markdownCodeBlock", "markdownCodeDelimiter", "markdownInlineCode",
          "RenderMarkdownCode", "RenderMarkdownCodeBlock", "RenderMarkdownCodeInline",
        }) do
          clear_bg(hl)
        end
      end,
    })
  end,
}


