-- Re-emit Progress events as tmux-wrapped OSC 9;4 so Ghostty shows a bar.
-- Nvim emits the bare sequence itself, which tmux drops.
if not vim.env.TMUX then
  return
end

local states = { running = 1, success = 0, failed = 2, cancel = 0 }
local KEEPALIVE_MS = 1000
local MAX_RUN_MS = 60 * 1000

local running = {} -- ids of in-flight progress messages
local last_osc = nil -- most recent sequence, re-sent by the keep-alive
local timer = nil
local started_at = 0

local function send(osc)
  -- tmux DCS passthrough: ESC chars inside must be doubled
  local wrapped = "\27Ptmux;" .. osc:gsub("\27", "\27\27") .. "\27\\"
  vim.api.nvim_ui_send(wrapped)
end

local function stop_keepalive()
  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end
end

-- Ghostty resets the bar after ~15s without an update, so re-send every 1s.
-- Give up after MAX_RUN_MS in case a finish event never arrives.
local function start_keepalive()
  if timer then
    return
  end
  started_at = vim.uv.now()
  timer = vim.uv.new_timer()
  timer:start(KEEPALIVE_MS, KEEPALIVE_MS, vim.schedule_wrap(function()
    if vim.uv.now() - started_at >= MAX_RUN_MS then
      send("\27]9;4;0;0\7")
      running = {}
      last_osc = nil
      stop_keepalive()
    elseif last_osc then
      send(last_osc)
    end
  end))
end

vim.api.nvim_create_autocmd("Progress", {
  callback = function(ev)
    local d = ev.data
    local st = states[d.status] or 3
    local pct = d.percent or 0
    if d.percent == nil and d.status == "running" then
      st = 3
    end

    -- track in-flight ids so one finishing doesn't clear another's bar
    if d.status == "running" then
      running[d.id] = true
    else
      running[d.id] = nil
      if next(running) ~= nil then
        return
      end
    end

    last_osc = string.format("\27]9;4;%d;%d\7", st, pct)
    send(last_osc)

    if next(running) ~= nil then
      start_keepalive()
    else
      stop_keepalive()
      last_osc = nil
    end
  end,
})
