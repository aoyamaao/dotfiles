return {
  {
    'neovim/nvim-lspconfig',
    opts = {
      servers = {
        rust_analyzer = {
          settings = {
            ['rust-analyzer'] = {
              check = { command = 'clippy' },
            },
          },
        },
      },
    },
  },
  {
    'stevearc/conform.nvim',
    opts = { formatters_by_ft = { rust = { 'rustfmt' } } },
  },
  -- rust-analyzerがclippy診断を出すのでlinterは不要
  { 'lewis6991/ts-install.nvim', opts = { ensure_install = { 'rust' } } },
}
