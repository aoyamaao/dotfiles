--=================================================================
-- autocmds.lua
--=================================================================
local api = vim.api

-- augroupで自動コマンドをグループ化して再読み込み時に重複しないようにする
local custom_autocmds = api.nvim_create_augroup('CustomAutoCmds', { clear = true })

--=================================================================
-- コメントの自動挿入設定
--=================================================================
api.nvim_create_autocmd('FileType', {
  pattern = '*',
  group = custom_autocmds,
  desc = 'Disable auto-commenting on new line',
  callback = function()
    vim.opt_local.formatoptions:remove('o')
  end,
})

--=================================================================
-- Markdown/Astro用：リスト自動継続
--=================================================================
local function continue_numbered_list()
  local line = api.nvim_get_current_line()
  local number, text = line:match('^%s*(%d+)%.%s+(.*)$')
  if not number or #number > 9 or vim.fn.col('.') <= #line then
    return api.nvim_feedkeys(vim.keycode('<CR>'), 'in', false)
  end
  if text == '' then
    return api.nvim_set_current_line('')
  end

  -- AstroのEnterによる再インデントを避け、元の字下げを保つ。
  local next_item = vim.keycode('<C-j>') .. (tonumber(number) + 1) .. '. '
  api.nvim_feedkeys(next_item, 'in', false)
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'markdown', 'mdx', 'markdown.mdx', 'astro' },
  group = custom_autocmds,
  desc = 'Enable list continuation for Markdown',
  callback = function()
    --  動作ルールの指定
    -- r: Enterを押した時
    -- o: o や O を押した時
    -- j: 連結時に不要な記号を消す
    vim.opt_local.formatoptions:append('roj')

    -- どの記号を継続対象にするか
    -- b: 記号の後に半角スペースが必要という意味
    vim.opt_local.comments = 'b:-,b:*'

    vim.keymap.set('i', '<CR>', continue_numbered_list, { buffer = true })
    local undo = vim.b.undo_ftplugin
    vim.b.undo_ftplugin = (undo and undo .. ' | ' or '') .. 'silent! iunmap <buffer> <CR>'
  end,
})

-- インデント幅を2にする
api.nvim_create_autocmd('FileType', {
  pattern = { 'lua', 'vim', 'c', 'cpp', 'nix', 'markdown' },
  group = custom_autocmds,
  desc = 'Set indent width to 2',
  callback = function()
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
  end,
})

--=================================================================
-- 自動フォーマット
--=================================================================
local format_on_save_group = api.nvim_create_augroup('FormatOnSave', { clear = true })
api.nvim_create_autocmd('BufWritePre', {
  group = format_on_save_group,
  pattern = '*',
  desc = 'Format buffer before saving',
  callback = function(args)
    local conform = require('conform')

    -- 戻り値で、フォーマットによって変更があったか(true)なかったか(nil)を取得。
    local formatted = conform.format({
      bufnr = args.buf,
      lsp_fallback = true,
    })

    -- 実際に変更があった場合のみ通知を出す
    if formatted then
      -- vim.scheduleを使って現在の保存処理が終わった直後に通知を実行
      vim.schedule(function()
        vim.notify(
          'Auto format complete! ' .. vim.fn.bufname(args.buf),
          vim.log.levels.INFO,
          { title = 'Conform' }
        )
      end)
    end
  end,
})

--=================================================================
-- IME自動切り替え
--=================================================================
if vim.fn.has('mac') == 1 then
  local ime_augroup = vim.api.nvim_create_augroup('ImeAutoSwitch', { clear = true })

  local function force_abc()
    os.execute('im-select com.apple.keylayout.ABC > /dev/null 2>&1 &')
  end

  -- InsertLeave: Esc, Ctrl+[, jj 等でノーマルモードに戻ったら英数
  -- FocusGained: ブラウザ等からNeovimに戻ったら英数
  vim.api.nvim_create_autocmd({ 'InsertLeave', 'FocusGained' }, {
    group = ime_augroup,
    callback = force_abc,
  })

  -- Ctrl+o: 一時ノーマルモードに入るときも英数
  vim.keymap.set('i', '<C-o>', function()
    force_abc()
    return '<C-o>'
  end, { expr = true, silent = true })
end
