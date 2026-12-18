local theme = require('theme_')

-- filetypes that only get the fold indicator, without git, diagnostics or numbers
local narrow_filetypes = {
  aerial = true,
  ['neo-tree'] = true,
  codecompanion = true,
  codecompanion_chat_input = true,
}

-- diffbandit's helper windows (number gutters, connector, overview, headers)
-- remap Normal; its file panes do not
local function not_diffbandit(args)
  return not vim.wo[args.win].winhighlight:find('Normal:DiffBandit', 1, true)
end

local function full_column(args)
  return not narrow_filetypes[vim.bo[args.buf].filetype] and not_diffbandit(args)
end

local function is_narrow(args)
  return narrow_filetypes[vim.bo[args.buf].filetype] == true and not_diffbandit(args)
end

return {
  'luukvbaal/statuscol.nvim',
  init = function()
    -- the statuscolumn can't be narrower than the native number/sign/fold
    -- columns, so shrink those on narrow filetypes. foldcolumn stays on for
    -- the fold indicator.
    vim.api.nvim_create_autocmd({ 'FileType', 'BufWinEnter' }, {
      group = vim.api.nvim_create_augroup('statuscol_narrow', { clear = true }),
      callback = function(ev)
        if narrow_filetypes[vim.bo[ev.buf].filetype] then
          for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
            vim.wo[win].number = false
            vim.wo[win].relativenumber = false
            vim.wo[win].signcolumn = 'no'
          end
        end
      end,
    })
  end,
  opts = function()
    local builtin = require('statuscol.builtin')
    return {
      segments = {
        { -- git bar, falls back to a plain border when the line has no sign
          sign = {
            namespace = { 'gitsigns_signs' },
            maxwidth = 1,
            colwidth = 1,
            auto = false,
            fillchar = theme.icons.vertical_border,
            fillcharhl = 'LineNr',
          },
          condition = { full_column },
          click = 'v:lua.ScSa',
        },
        { -- diagnostics, highest severity only, border when empty
          sign = {
            namespace = { 'diagnostic%.signs' },
            maxwidth = 1,
            colwidth = 1,
            auto = false,
            fillchar = theme.icons.vertical_border,
            fillcharhl = 'LineNr',
          },
          condition = { full_column },
          click = 'v:lua.ScSa',
        },
        { -- fold indicator, leftmost
          text = { builtin.foldfunc },
          condition = { not_diffbandit },
          click = 'v:lua.ScFa',
        },
        { -- right-aligned numbers, with wrap and virtual-line icons
          text = {
            function(args, segment)
              if args.virtnum > 0 then
                return '%=' .. theme.icons.wrap .. ' '
              elseif args.virtnum < 0 then
                return '%=' .. theme.icons.virtual_line .. ' '
              end
              return builtin.lnumfunc(args, segment) .. ' '
            end,
          },
          condition = { full_column },
          click = 'v:lua.ScLa',
        },
        { -- extra space after the fold icon on narrow windows
          text = { ' ' },
          condition = { is_narrow },
        },
      },
    }
  end,
}
