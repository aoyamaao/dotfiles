return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    lazy = false, -- mainブランチは遅延読み込みに対応していない
  },
  {
    'lewis6991/ts-install.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    event = 'VeryLazy',
    opts = {
      -- Neovimに同梱されているパーサーは言語別設定から省く
      ensure_install = require('core.language').parsers,
      auto_install = false,
    },
    config = function(_, opts)
      require('ts-install').setup(opts)

      vim.api.nvim_create_autocmd('FileType', {
        callback = function()
          pcall(vim.treesitter.start)
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
}
