return {
  extensions = { rules = 'bzl' },
  filetypes = { 'bzl' },
  formatters = {
    { name = 'buildifier', config = { prepend_args = { '-type=build' } } },
  },
  -- BUILDファイルや.bzlファイルをStarlarkとして解析する
  parsers = { { name = 'starlark', filetypes = { 'bzl' } } },
}
