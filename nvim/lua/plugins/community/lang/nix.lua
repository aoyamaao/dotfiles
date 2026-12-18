return {
  filetypes = { 'nix' },
  lsp = { { name = 'nixd', install = false } },
  formatters = {
    {
      name = 'nixfmt',
      install = false,
      -- 引数「-」を省くと、標準入力から読み込む際にnixfmtが警告を出す
      config = { command = 'nixfmt', args = { '-' }, stdin = true },
    },
  },
  linters = { 'statix' },
  parsers = { 'nix' },
}
