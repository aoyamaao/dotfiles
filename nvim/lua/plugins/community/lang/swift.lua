return {
  {
    'neovim/nvim-lspconfig',
    opts = {
      servers = {
        sourcekit = {
          cmd = { vim.trim(vim.fn.system('xcrun -f sourcekit-lsp')) },
        },
      },
    },
  },
  {
    'stevearc/conform.nvim',
    opts = { formatters_by_ft = { swift = { 'swift' } } },
  },
  -- sourcekit-lspがSwiftの診断を出すのでlinterは不要
  { 'lewis6991/ts-install.nvim', opts = { ensure_install = { 'swift' } } },
}
