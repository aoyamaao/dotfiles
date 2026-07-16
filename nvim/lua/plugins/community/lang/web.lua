return {
  { 'neovim/nvim-lspconfig', opts = { servers = { ts_ls = {} } } },
  {
    'stevearc/conform.nvim',
    opts = {
      formatters_by_ft = {
        javascript = { 'prettier' },
        typescript = { 'prettier' },
        javascriptreact = { 'prettier' },
        typescriptreact = { 'prettier' },
        html = { 'prettier' },
        css = { 'prettier' },
      },
    },
  },
  {
    'lewis6991/ts-install.nvim',
    opts = { ensure_install = { 'html', 'css', 'javascript', 'typescript', 'tsx' } },
  },
}
