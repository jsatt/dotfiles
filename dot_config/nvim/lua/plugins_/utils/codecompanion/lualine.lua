local usage = require('plugins_.utils.codecompanion.usage')

local M = {}

function M.adapter()
  local u = usage.get()
  if not u or not u.adapter then
    return ''
  end
  if u.model and u.model ~= '' then
    return u.adapter .. ' · ' .. tostring(u.model)
  end
  return u.adapter
end

function M.cycles()
  local u = usage.get()
  if not u or not u.cycles then
    return ''
  end
  return 'cycle ' .. u.cycles
end

function M.tokens()
  local u = usage.get()
  if not u or u.tokens == 0 then
    return ''
  end
  return u.tokens .. ' tokens'
end

function M.context()
  local u = usage.get()
  if not u or not u.context then
    return ''
  end
  return 'ctx ' .. u.context.percent .. '%%'
end

function M.cost()
  local u = usage.get()
  if not u or not u.cost then
    return ''
  end
  local c = u.cost
  if c.currency == 'USD' then
    return string.format('$%.2f', c.amount)
  end
  return string.format('%.2f %s', c.amount, c.currency)
end

return M
