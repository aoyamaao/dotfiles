return {
  'nvim-neo-tree/neo-tree.nvim',
  branch = 'v3.x',
  lazy = false,
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-tree/nvim-web-devicons',
    'MunifTanjim/nui.nvim',
  },
  keys = {
    {
      '<leader>e',
      function()
        require('neo-tree.command').execute({ toggle = true, dir = vim.uv.cwd() })
      end,
      desc = 'Toggle Neo-tree',
    },
  },

  config = function()
    local function resize(delta)
      return function(state)
        -- 自動拡張が有効だと再描画時に縮めた幅が元に戻る。eで再開できる。
        state.window.auto_expand_width = false
        vim.cmd('vertical resize ' .. delta)
      end
    end

    -- 詳細表示の間だけ、標準のサイズ欄に権限を併記する。
    local common = require('neo-tree.sources.common.components')
    local function file_details(config, node, state)
      if not vim.w[state.winid].neo_tree_details then
        return common.file_size(config, node, state)
      end
      local size = common.file_size({ width = 8 }, node, state)
      local permissions = node:get_depth() == 1 and 'Mode' or vim.fn.getfperm(node.path)
      local mode = { text = ('  %9s  '):format(permissions), highlight = size.highlight }
      local fields = { mode, size }
      -- 88列未満では標準の更新日時欄が隠れるので、短い形式で補う。
      if vim.api.nvim_win_get_width(state.winid) < 88 then
        fields[3] = common.last_modified({ width = 14, format = '%y-%m-%d %H:%M' }, node, state)
      end
      return fields
    end

    local function toggle_details(state)
      local win = vim.w[state.winid]
      local previous = win.neo_tree_details
      if previous then
        win.neo_tree_details = nil
        state.window.auto_expand_width = previous.auto
        vim.api.nvim_win_set_width(state.winid, previous.width)
      else
        local width = vim.api.nvim_win_get_width(state.winid)
        win.neo_tree_details = { width = width, auto = state.window.auto_expand_width }
        -- 詳細欄が画面外に押し出されないよう、名前の自動拡張を一時停止する。
        state.window.auto_expand_width = false
        vim.api.nvim_win_set_width(state.winid, math.max(88, width))
      end
      -- 詳細欄を含む幅を自動拡張の基準に残さない。
      state.longest_node = 0
      state.win_width = vim.api.nvim_win_get_width(state.winid)
      require('neo-tree.ui.renderer').redraw(state)
    end

    -- ソースを切り替えるコマンドを生成する (b/g/fで共通の形に揃える)
    local function toggle_source(source)
      return function()
        require('neo-tree.command').execute({ source = source, toggle = true })
      end
    end

    -- ノードのパスを形式を選んでクリップボードへコピーする
    local function copy_path(state)
      local path = state.tree:get_node():get_id()
      local modify = vim.fn.fnamemodify
      local choices = {
        { label = '絶対パス       ', value = path },
        { label = '相対パス(CWD)  ', value = modify(path, ':.') },
        { label = '相対パス(HOME) ', value = modify(path, ':~') },
        { label = 'ファイル名     ', value = modify(path, ':t') },
      }
      vim.ui.select(choices, {
        prompt = 'コピーする形式:',
        format_item = function(item)
          return item.label .. '  ' .. item.value
        end,
      }, function(choice)
        if choice then
          vim.fn.setreg('+', choice.value)
          vim.notify('Copied: ' .. choice.value)
        end
      end)
    end

    require('neo-tree').setup({
      close_if_last_window = true,
      sources = {
        'filesystem',
        'buffers',
        'git_status',
      },
      window = {
        position = 'left',
        width = 50,
        mappings = {
          ['-'] = { resize('-10'), desc = '幅を10列縮める' },
          ['+'] = { resize('+10'), desc = '幅を10列広げる' },
          ['I'] = { toggle_details, desc = '詳細一覧を切り替える' },
          -- ソース切り替え
          ['b'] = toggle_source('buffers'),
          ['g'] = toggle_source('git_status'),
          ['f'] = toggle_source('filesystem'),
          -- コピー・移動(行き先を相対パスで表示)
          ['c'] = { 'copy', config = { show_path = 'relative' } },
          ['m'] = { 'move', config = { show_path = 'relative' } },
          -- パスをクリップボードへ(形式を選択)
          ['Y'] = copy_path,
        },
      },
      buffers = { components = { file_size = file_details } },
      git_status = { components = { file_size = file_details } },
      filesystem = {
        components = { file_size = file_details },
        -- 現在開いているファイルに自動追従する
        follow_current_file = {
          enabled = true, -- 追従を有効化
          leave_dirs_open = false, -- 別フォルダのファイルを開いたときに以前のフォルダを自動で閉じる
        },
        -- 裏側のファイル変更を即座にツリーに反映させる
        use_libuv_file_watcher = true,
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = true,
        },
      },
    })
  end,
}
