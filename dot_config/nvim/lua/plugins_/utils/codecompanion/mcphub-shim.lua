-- Compat shim: mcphub 7cd5db3 tool registration vs codecompanion v20.
-- Mirrors the essential parts of ravitemer/mcphub.nvim PR #279. Remove once mcphub ships it.
local M = {}

local function adapt_tool(tool)
  local cb = tool.callback
  if type(cb) ~= "table" then
    return
  end

  local old_cmds = cb.cmds or {}
  local old_output = cb.output or {}

  local resolved = vim.tbl_extend("force", {}, cb, {
    cmds = vim.tbl_map(function(old)
      return function(self, action, opts)
        return old(self, action, nil, opts.output_cb)
      end
    end, old_cmds),
    output = {
      success = old_output.success and function(self, data, meta)
        return old_output.success(self, { chat = meta.tools.chat }, meta.cmd, data)
      end,
      error = old_output.error and function(self, data, meta)
        return old_output.error(self, { chat = meta.tools.chat }, meta.cmd, data)
      end,
    },
  })

  tool.callback = function()
    return resolved
  end
end

local function adapt_all()
  local tools = require("codecompanion.config").interactions.chat.tools
  for key, tool in pairs(tools) do
    if key ~= "groups" and key ~= "opts" and type(tool) == "table" and type(tool.id) == "string" and tool.id:match("^mcp_") then
      adapt_tool(tool)
    end
  end
end

-- Old-style add_tool_output(tool, text, display) -> v20 add_tool_output(tool, { content = text })
local function patch_chat()
  local Chat = require("codecompanion.interactions.chat")
  if Chat._mcphub_shimmed then
    return
  end
  local orig = Chat.add_tool_output
  Chat.add_tool_output = function(self, tool, opts, display)
    if type(opts) == "string" then
      orig(self, tool, { content = opts })
      if display then
        self:add_buf_message(
          { role = require("codecompanion.config").constants.LLM_ROLE, content = display },
          { type = self.MESSAGE_TYPES.TOOL_MESSAGE }
        )
      end
      return
    end
    return orig(self, tool, opts)
  end
  Chat._mcphub_shimmed = true
end

function M.setup()
  patch_chat()
  local tools = require("mcphub.extensions.codecompanion.tools")

  local orig_static = tools.create_static_tools
  tools.create_static_tools = function(...)
    local result = orig_static(...)
    for key, tool in pairs(result) do
      if key ~= "groups" and type(tool) == "table" then
        adapt_tool(tool)
      end
    end
    return result
  end

  local orig_register = tools.register
  tools.register = function(...)
    local ret = orig_register(...)
    adapt_all()
    return ret
  end
end

-- Exposed so a running session can re-adapt already-registered tools.
M.adapt_all = adapt_all

return M
