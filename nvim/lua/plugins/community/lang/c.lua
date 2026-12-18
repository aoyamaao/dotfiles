return {
  filetypes = { 'c', 'cpp' },
  lsp = {
    -- Xcode付属のclangdからclang-tidyの診断も受け取るため、リンターは別途設定しない
    { name = 'clangd', install = false, config = { cmd = { 'clangd', '--clang-tidy' } } },
  },
  formatters = { 'clang-format' },
  -- C言語のパーサーはNeovimに同梱されているため、C++用だけを追加する
  parsers = { 'cpp' },
}
