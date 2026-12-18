return {
  filetypes = { 'rust' },
  lsp = {
    {
      name = 'rust_analyzer',
      install = false,
      config = {
        settings = {
          ['rust-analyzer'] = { check = { command = 'clippy' } },
        },
      },
    },
  },
  formatters = { { name = 'rustfmt', install = false } },
  parsers = { 'rust' },
}
