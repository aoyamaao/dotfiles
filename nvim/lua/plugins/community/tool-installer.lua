return {
  {
    'mason-org/mason.nvim',
    opts = {},
  },
  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    dependencies = {
      'mason-org/mason.nvim',
      -- lua_lsからlua-language-serverへの変換など、パッケージ名の特定にだけ使う
      -- 言語サーバーの有効化はnvim/lua/plugins/community/lsp.luaで行う
      'mason-org/mason-lspconfig.nvim',
    },
    opts = {
      ensure_installed = require('core.language').packages,
    },
  },
}
