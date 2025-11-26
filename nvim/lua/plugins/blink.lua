return {
  'Saghen/blink.cmp',
  version = '1.*', -- use prebuilt fuzzy matcher binaries
  opts = {
    fuzzy = {
      implementation = "lua", -- silence missing native fuzzy warning
    },
	  enabled = function()
		  return not vim.tbl_contains({
			  'markdown'
		  }, vim.bo.filetype)
	  end,
	  completion = {
		  documentation = {
			  auto_show = true
		  },
	  },
	  sources = {
		  default = { 'lsp', 'path', 'snippets', 'buffer' }
	  }
  }
}
