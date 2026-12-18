return {
  filetypes = { 'swift' },
  lsp = {
    { name = 'sourcekit', install = false, config = { cmd = { 'xcrun', 'sourcekit-lsp' } } },
  },
  formatters = { { name = 'swift', install = false } },
  parsers = { 'swift' },
}
