return {
  { 'neovim/nvim-lspconfig', opts = { servers = { astro = {} } } },
  { 'stevearc/conform.nvim', opts = { formatters_by_ft = { astro = { 'prettier' } } } },
  { 'lewis6991/ts-install.nvim', opts = { ensure_install = { 'astro' } } },
}
