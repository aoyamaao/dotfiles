-- nvim/lua/plugins/community/lang/以下の言語別設定を読み込み、
-- 各プラグインに渡す設定とMasonのインストール対象をまとめる
local language = {
  servers = {},
  formatters_by_ft = {},
  formatters = {},
  linters_by_ft = {},
  linters = {},
  parsers = {},
  packages = {},
}

local function normalize(entry)
  if type(entry) == 'string' then
    return { name = entry }
  end
  assert(type(entry.name) == 'string', 'ツール名は文字列で指定してください')
  return entry
end

local function append_once(list, name)
  if not vim.tbl_contains(list, name) then
    table.insert(list, name)
  end
end

local function register_tool(entry, configs)
  local tool = normalize(entry)

  -- 自動インストールを無効にしても、ツールの設定はプラグインに渡す
  if tool.install ~= false then
    append_once(language.packages, tool.package or tool.name)
  end

  -- 同じツールを複数の言語で使う場合も、設定は一つしか登録できない
  if tool.config and next(tool.config) then
    local existing = configs[tool.name]
    if existing and next(existing) and not vim.deep_equal(existing, tool.config) then
      error(tool.name .. 'の設定が言語ごとに異なります')
    end
    configs[tool.name] = tool.config
  end
  return tool.name
end

local function register_by_filetype(filetypes, entries, by_filetype, configs)
  for _, entry in ipairs(entries or {}) do
    local name = register_tool(entry, configs)
    for _, filetype in ipairs(filetypes) do
      by_filetype[filetype] = by_filetype[filetype] or {}
      append_once(by_filetype[filetype], name)
    end
  end
end

local function register(settings)
  if settings.extensions then
    vim.filetype.add({ extension = settings.extensions })
  end

  -- 言語別設定のfiletypesはフォーマッターとリンターの適用先にだけ使う
  -- LSPを起動するファイルタイプはnvim-lspconfigがサーバーごとに定義している
  for _, entry in ipairs(settings.lsp or {}) do
    local name = register_tool(entry, language.servers)
    language.servers[name] = language.servers[name] or {}
  end

  register_by_filetype(
    settings.filetypes,
    settings.formatters,
    language.formatters_by_ft,
    language.formatters
  )
  register_by_filetype(
    settings.filetypes,
    settings.linters,
    language.linters_by_ft,
    language.linters
  )

  for _, entry in ipairs(settings.parsers or {}) do
    local parser = normalize(entry)
    if parser.filetypes then
      vim.treesitter.language.register(parser.name, parser.filetypes)
    end
    if parser.install ~= false then
      append_once(language.parsers, parser.name)
    end
  end
end

local files = vim.api.nvim_get_runtime_file('lua/plugins/community/lang/*.lua', true)
table.sort(files)
for _, file in ipairs(files) do
  register(dofile(file))
end

return language
