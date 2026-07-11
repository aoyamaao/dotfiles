vim.filetype.add({
  extension = {
    rules = 'bzl',
  },
})

return {
  {
    'stevearc/conform.nvim',
    opts = {
      formatters_by_ft = {
        bzl = { 'buildifier' },
      },
      formatters = {
        buildifier = {
          prepend_args = { '-type=build' },
        },
      },
    },
  },
}
