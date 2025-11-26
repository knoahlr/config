return {
  "sainnhe/gruvbox-material",
  priority = 1000,
  config = function()
    -- Recommended for GUI and modern terminals
    vim.o.termguicolors = true

    -- Light mode settings
    vim.g.gruvbox_material_background = "soft"      -- soft | medium | hard
    vim.g.gruvbox_material_foreground = "mix"       -- original | mix | material
    vim.g.gruvbox_material_ui_contrast = "low"      -- low for pastel UI
    vim.g.gruvbox_material_enable_bold = 1
    vim.g.gruvbox_material_enable_italic = 1
    vim.g.gruvbox_material_disable_terminal_colors = 1 -- avoid cterm palette issues

    -- Slightly desaturated colors (VS Code-like light palette)
    vim.g.gruvbox_material_colors_override = {
      bg0 = { "#fbf1c7", "230" }, -- provide gui and cterm pair
    }

    vim.o.background = "light"
    vim.cmd("colorscheme gruvbox-material")

    -- Flatten code block backgrounds (Markdown/render-markdown)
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
}
