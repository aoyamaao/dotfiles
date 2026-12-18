return {
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = 'luvit-meta/library', words = { 'vim%.uv' } },
      },
    },
  },
  { 'Bilal2453/luvit-meta', lazy = true },
  {
    'neovim/nvim-lspconfig',
    dependencies = { 'mason-org/mason.nvim', 'b0o/schemastore.nvim' },
    opts = {
      servers = require('core.language').servers,
    },
    config = function(_, opts)
      local lsp_core = require('core.lsp')

      vim.lsp.config('*', {
        on_attach = lsp_core.on_attach,
        capabilities = lsp_core.capabilities,
      })

      for name, cfg in pairs(opts.servers) do
        if next(cfg) ~= nil then
          vim.lsp.config(name, cfg)
        end
        vim.lsp.enable(name)
      end
    end,
  },
}
