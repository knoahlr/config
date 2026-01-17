-- Basic Options
vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = truea
vim.o.wrap = false
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.smartindent = true

-- Appearance
vim.o.termguicolors = true

-- Persist last-used colorscheme across sessions
local state_dir = vim.fn.stdpath("state")
vim.fn.mkdir(state_dir, "p")
local cs_file = state_dir .. "/last_colorscheme.txt"

-- Load last saved colorscheme (if any)
do
  local f = io.open(cs_file, "r")
  if f then
    local name = f:read("*l")

    f:close()
    if name and name ~= "" then

      pcall(vim.cmd.colorscheme, name)
    end
  end
end

-- Auto-save on any colorscheme change

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    local name = vim.g.colors_name
    if not name or name == "" then

      return
    end
    local f = io.open(cs_file, "w")
    if f then
      f:write(name)
      f:close()
    end
  end,
})
