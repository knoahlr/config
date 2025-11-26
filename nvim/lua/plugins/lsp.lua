return {
  {
    'mason-org/mason.nvim',
    lazy = true,
    cmd = 'Mason',
    opts = {}
  },
  {
	'neovim/nvim-lspconfig',
	config = function()
		vim.api.nvim_create_autocmd('LspAttach', {
			callback = function(args)
				local client = vim.lsp.get_client_by_id(args.data.client_id)
			end
		})

		vim.lsp.enable({'clangd', 'pyright', 'typescript', 'luals'})
	end
}}
