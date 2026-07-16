return {
  { 'neovim/nvim-lspconfig', opts = { servers = { jsonls = {} } } },
  { 'stevearc/conform.nvim', opts = { formatters_by_ft = { json = { 'prettier' } } } },
  { 'lewis6991/ts-install.nvim', opts = { ensure_install = { 'json' } } },
}
