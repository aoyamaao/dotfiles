return {
  {
    'neovim/nvim-lspconfig',
    opts = { servers = { clangd = { cmd = { 'clangd', '--clang-tidy' } } } },
  },
  {
    'stevearc/conform.nvim',
    opts = { formatters_by_ft = { c = { 'clang-format' }, cpp = { 'clang-format' } } },
  },
  -- C言語のParserはNeovim 0.12 本体同梱のため追加不要
  { 'lewis6991/ts-install.nvim', opts = { ensure_install = { 'cpp' } } },
  -- clangdがclang-tidy診断を出すのでlinterは不要
}
