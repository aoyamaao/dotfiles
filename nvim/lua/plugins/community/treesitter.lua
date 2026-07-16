return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    lazy = false, -- main版はlazy-loading非対応
  },
  {
    'lewis6991/ts-install.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    event = 'VeryLazy',
    opts = {
      -- Neovim(v0.12)本体同梱のparserはlib/nvim/parser/*.soとして自動ロードされるため追加不要
      -- (c, lua, markdown, markdown_inline, query, vim, vimdoc)
      ensure_install = {},
      auto_install = false,
    },
    opts_extend = { 'ensure_install' },
    config = function(_, opts)
      require('ts-install').setup(opts)

      -- ハイライト・インデントを有効化
      vim.api.nvim_create_autocmd('FileType', {
        callback = function()
          pcall(vim.treesitter.start)
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
}
