return {
  'mfussenegger/nvim-lint',
  opts = {
    linters_by_ft = {},
  },
  config = function(_, opts)
    local lint = require('lint')
    lint.linters_by_ft = opts.linters_by_ft

    vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost', 'InsertLeave' }, {
      group = vim.api.nvim_create_augroup('nvim-lint', { clear = true }),
      callback = function()
        lint.try_lint(nil, {
          -- リンター未導入の場合は実行しない
          filter = function(linter)
            return vim.fn.executable(linter.cmd) == 1
          end,
        })
      end,
    })
  end,
}
