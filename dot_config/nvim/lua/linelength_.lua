local M = {}

local SOFT_LIMIT = 80 -- column where the highlighted range starts
local DEFAULT = 99
local FT_DEFAULTS = { python = 99, lua = 120, markdown = 80, gitcommit = 72 }

local JS = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'json', 'css', 'html' }

local SOURCES = {
  {
    fts = { 'python' },
    files = { 'pyproject.toml' },
    pattern = 'line[-_]length%s*=%s*(%d+)',
  },
  {
    fts = { 'python' },
    files = { '.flake8', 'setup.cfg', 'tox.ini' },
    pattern = 'max[-_]line[-_]length%s*=%s*(%d+)',
  },
  {
    fts = { 'lua' },
    files = { 'stylua.toml', '.stylua.toml' },
    pattern = 'column_width%s*=%s*(%d+)',
  },
  {
    fts = JS,
    files = { '.prettierrc', '.prettierrc.json', 'package.json' },
    pattern = '"printWidth"%s*:%s*(%d+)',
  },
  {
    fts = { 'rust' },
    files = { 'rustfmt.toml', '.rustfmt.toml' },
    pattern = 'max_width%s*=%s*(%d+)',
  },
}

local function read(path)
  local f = io.open(path, 'r')
  if not f then
    return nil
  end
  local s = f:read('*a')
  f:close()
  return s
end

local function from_project(ft, dir)
  for _, src in ipairs(SOURCES) do
    if vim.tbl_contains(src.fts, ft) then
      local found = vim.fs.find(src.files, { upward = true, path = dir, type = 'file' })[1]
      local content = found and read(found)
      local width = content and tonumber(content:match(src.pattern))
      if width then
        return width
      end
    end
  end
end

function M.hard_limit(buf)
  local ec = vim.b[buf].editorconfig
  local ec_width = ec and tonumber(ec.max_line_length)
  if ec_width then
    return ec_width
  end
  local name = vim.api.nvim_buf_get_name(buf)
  local dir = name ~= '' and vim.fs.dirname(name) or vim.uv.cwd()
  return from_project(vim.bo[buf].filetype, dir) or FT_DEFAULTS[vim.bo[buf].filetype] or DEFAULT
end

function M.apply(buf)
  if vim.bo[buf].buftype ~= '' then
    return
  end
  local hard = M.hard_limit(buf)
  -- hard limit at or below the soft limit: highlight just the hard limit column
  local soft = math.min(SOFT_LIMIT, hard)
  vim.bo[buf].textwidth = hard
  vim.wo.colorcolumn = table.concat(vim.fn.range(soft, hard), ',')
end

function M.setup()
  vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType' }, {
    group = vim.api.nvim_create_augroup('DynamicLineLength', { clear = true }),
    callback = function(args)
      M.apply(args.buf)
    end,
  })
end

return M
