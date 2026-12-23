local M = {}

-- chat bufnr -> { cost = { amount, currency }?, size = number? }
-- Only fields the model/agent actually reported in a response.
M.reported = {}

local function remember(bufnr, key, value)
  M.reported[bufnr] = M.reported[bufnr] or {}
  M.reported[bufnr][key] = value
end

function M.init()
  local Connection = require("codecompanion.acp")
  local orig = Connection.handle_incoming_request_or_notification

  Connection.handle_incoming_request_or_notification = function(self, notification)
    if type(notification) == "table"
      and notification.method == "session/update"
      and notification.params
      and notification.params.update
      and notification.params.update.sessionUpdate == "usage_update"
    then
      local update = notification.params.update
      if vim.g.codecompanion_usage_debug then
        vim.schedule(function() vim.notify(vim.inspect(update), vim.log.levels.INFO) end)
      end
      local chat = self:get_chat(notification.params.sessionId)
      if chat then
        if type(update.cost) == "table" and type(update.cost.amount) == "number" then
          remember(chat.bufnr, "cost", { amount = update.cost.amount, currency = update.cost.currency or "USD" })
        end
        if type(update.size) == "number" and update.size > 0 then
          remember(chat.bufnr, "size", update.size)
        end
        -- vim.schedule(function() vim.cmd("redrawstatus!") end)
      end
    end
    return orig(self, notification)
  end
end

---Context window: what the model/agent reported first (it can change mid-session),
---then CodeCompanion's model info
---@return number?
local function context_window(bufnr, meta)
  local reported = M.reported[bufnr]
  if reported and reported.size then
    return reported.size
  end
  local info = meta.adapter and meta.adapter.model_info
  local known = info and info.meta and info.meta.context_window
  if type(known) == "number" and known > 0 then
    return known
  end
  return nil
end

---@param bufnr? integer defaults to the current buffer; a chat's input buffer resolves to its chat
---@return table? { adapter?, model?, tokens, cost?, context?: { used, size, percent }, cycles? }
function M.get(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local all = _G.codecompanion_chat_metadata
  if not all then
    return nil
  end

  -- The input split has no metadata of its own; ask CodeCompanion which chat owns it
  if not all[bufnr] then
    local chat = require("codecompanion").buf_get_chat(bufnr)
    if not chat or not chat.bufnr then
      return nil
    end
    bufnr = chat.bufnr
  end

  local meta = all[bufnr]
  if not meta then
    return nil
  end

  local tokens = meta.tokens or 0
  local result = {
    adapter = meta.adapter and meta.adapter.name,
    model = meta.adapter and meta.adapter.model,
    tokens = tokens,
    cost = M.reported[bufnr] and M.reported[bufnr].cost,
    cycles = meta.cycles,
  }

  local size = tokens > 0 and context_window(bufnr, meta) or nil
  if size then
    result.context = { used = tokens, size = size, percent = math.floor(tokens / size * 100 + 0.5) }
  end
  return result
end

return M
