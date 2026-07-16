return {
  {
    'stevearc/conform.nvim',
    opts = { formatters_by_ft = { markdown = { 'prettier' }, mdx = { 'prettier' } } },
  },
  -- ParserはNeovim(v0.12)本体同梱のため追加不要
}
