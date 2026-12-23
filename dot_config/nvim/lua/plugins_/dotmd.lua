-- Checkbox states that carry over to the next day's todo; anything else ([x], [-]) is finished
local ROLLOVER_STATES = { [' '] = true, ['/'] = true }

---Replacement for dotmd.todos.rollover_previous_todo_to_today: moves tasks in
---ROLLOVER_STATES, along with their indented continuation lines and sub-items
---@param todo_dir string
---@param today string|osdate
---@param header_text string
---@return string[]|nil, string|nil
local function rollover_previous_todo_to_today(todo_dir, today, header_text)
  local previous = require('dotmd.directories').get_nearest_previous_from_date(todo_dir, today)
  if not previous then
    return nil, nil
  end

  local moved, kept = {}, {}
  local in_tasks, moving = false, false
  for _, line in ipairs(vim.fn.readfile(previous)) do
    if line:match('^##%s+' .. header_text) then
      in_tasks, moving = true, false
      table.insert(kept, line)
    elseif in_tasks and line:match('^##') then
      in_tasks, moving = false, false
      table.insert(kept, line)
    elseif in_tasks and line:match('^%- %[.%]') then
      moving = ROLLOVER_STATES[line:match('^%- %[(.)%]')] == true
      table.insert(moving and moved or kept, line)
    elseif moving and line:match('^%s+%S') then
      table.insert(moved, line)
    else
      moving = false
      table.insert(kept, line)
    end
  end

  if #moved == 0 then
    return nil, nil
  end

  require('dotmd.utils').safe_writefile(kept, previous)
  return moved, previous
end

return {
  'y3owk1n/dotmd.nvim',
  version = '*',
  dependencies = { 'nvim-telescope/telescope.nvim' },
  opts = {
    root_dir = '~/notes',
    picker = 'telescope',
    default_split = 'vertical',
    rollover_todo = {
      enabled = true,
    },
  },
  config = function(_, opts)
    require('dotmd').setup(opts)
    require('dotmd.todos').rollover_previous_todo_to_today = rollover_previous_todo_to_today
  end,
}
