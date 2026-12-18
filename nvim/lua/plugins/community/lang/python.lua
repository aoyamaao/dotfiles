return {
  filetypes = { 'python' },
  lsp = { 'pyright' },
  -- Conformのruff_formatとnvim-lintのruffは同じ実行ファイルを使う
  formatters = { { name = 'ruff_format', package = 'ruff' } },
  linters = { 'ruff' },
  parsers = { 'python' },
}
