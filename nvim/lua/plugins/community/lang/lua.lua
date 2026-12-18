return {
  filetypes = { 'lua' },
  lsp = { 'lua_ls' },
  formatters = { 'stylua' },
  -- 編集中のファイルがあるディレクトリから.luacheckrcを探す
  linters = { { name = 'luacheck', config = { use_file_directory = true } } },
}
