local language = require('core.language')

return {
  'mfussenegger/nvim-lint',
  opts = {
    linters_by_ft = language.linters_by_ft,
    linters = language.linters,
  },
  config = function(_, opts)
    local lint = require('lint')
    lint.linters_by_ft = opts.linters_by_ft

    -- ファイルに応じて設定が変わるリンターもあるため、実行時に既定の設定を取得する
    for name, config in pairs(opts.linters) do
      local definition = lint.linters[name]
      local overrides = vim.deepcopy(config)
      overrides.use_file_directory = nil

      lint.linters[name] = function()
        local defaults = definition
        if type(defaults) == 'function' then
          defaults = defaults()
        end

        local linter = vim.tbl_deep_extend('keep', overrides, defaults or {})
        if config.use_file_directory then
          local directory = vim.fn.expand('%:p:h')
          if vim.fn.isdirectory(directory) == 1 then
            linter.cwd = directory
          end
        end
        return linter
      end
    end

    vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost', 'InsertLeave' }, {
      group = vim.api.nvim_create_augroup('nvim-lint', { clear = true }),
      callback = function()
        lint.try_lint(nil, {
          -- リンター未導入の場合は実行しない
          filter = function(linter)
            local command = type(linter.cmd) == 'function' and linter.cmd() or linter.cmd
            return vim.fn.executable(command) == 1
          end,
        })
      end,
    })
  end,
}
