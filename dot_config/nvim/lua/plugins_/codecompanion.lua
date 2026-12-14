local utils = require('utils_')

return {
  "olimorris/codecompanion.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-treesitter/nvim-treesitter",
    {
      "ravitemer/codecompanion-history.nvim",
      config = function()
        -- Title generation picks the first user-role message without tag/reference/context_id,
        -- which is the hidden rules (CLAUDE.md) message. Generate titles from visible messages only.
        local TitleGenerator = require("codecompanion._extensions.history.title_generator")
        local orig_generate = TitleGenerator.generate
        TitleGenerator.generate = function(self, chat, callback, is_refresh)
          local visible = vim.tbl_filter(function(msg)
            return not (msg.opts and msg.opts.visible == false)
          end, chat.messages or {})
          local proxy = setmetatable({ messages = visible }, { __index = chat })
          return orig_generate(self, proxy, callback, is_refresh)
        end
      end,
    },
    {
      "ravitemer/mcphub.nvim",
      dependencies = {
        "nvim-lua/plenary.nvim",
      },
      build = "bundled_build.lua", -- Bundles `mcp-hub` binary along with the neovim plugin
      config = function()
        require("mcphub").setup({
          use_bundled_binary = true, -- Use local `mcp-hub` binary
        })
      end,
    },
    -- {
    --   "Davidyz/VectorCode",
    --   dependencies = { "nvim-lua/plenary.nvim" },
    --   config = function()
    --     require('vectorcode').setup({
    --       async_backend = 'lsp',
    --     })
    --   end,
    -- }
    -- {  -- May be needed to setup Copliot Auth
    --   "zbirenbaum/copilot.lua",
    --   cmd = "Copilot",
    --   event = "InsertEnter",
    --   config = function()
    --     require("copilot").setup({})
    --   end,
    -- }
  },
  -- init = function()
  --   require("plugins_.utils.codecompanion.fidget-spinner"):init()
  -- end,
  config = function()
    require('plugins_.utils.codecompanion.mcphub-shim').setup() -- compat for mcphub tools on codecompanion v20
    require('codecompanion').setup({
      display = {
        -- diff = {
        --   enabled = false,
        -- },
        chat = {
          show_header_separator = true,
          -- show_settings = true,
          -- start_in_insert_mode = false,
          input = {
            layout = "split",
            height = 8,
          },
          window = {
            pertab = true, -- each tab keeps its own chat window
          },
        },
      },
      interactions = {
        chat = {
          adapter = {
            name = "claude_code",
            model = "sonnet",
          },
          keymaps = {
            send = {
              modes = { n = "<CR><CR>", i = "<CR><CR>" },
            },
            close = {
              condition = function() return false end,
            },
          },
          sessions = {
            enabled = true,
            autosave = true,
            continuous_save = true,
            save_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "codecompanion", "sessions"),
          },
          opts = {
            context_management = {
              compaction = {
                adapter = {
                  name = 'ollama',
                  model = 'qwen3.8:latest',
                },
              },
            },
          },
          tools = {
            ["read_file"] = {
              opts = {
                permissions = {
                  always_allow = { "~/.claude/skills/**" },
                },
              },
            },
            ["run_command"] = {
              opts = {
                judge = true,
                permissions = {
                  always_allow = {
                    "git",
                    "ls",
                    "pwd",
                    "cat",
                    "head",
                    "tail",
                    "wc",
                    "grep",
                    "rg",
                  },
                  always_confirm = {
                    "git push --force",
                    "git push -f",
                    "git reset --hard",
                    "git clean",
                    "git checkout .",
                    "git restore",
                    "git branch -D",
                    "git rebase",
                    "git config",
                  },
                  always_deny = { "rm -rf *" },
                },
              },
            },
            ["web_search"] = {
              opts = {
                adapter = "duckduckgo",
              },
            },
            ["fetch_webpage"] = {
              opts = {
                adapter = "markitdown",
              },
            },
          },
        },
        cmd = {
          adapter = {
            name = 'ollama',
            model = 'qwen3.8:latest',
          },
        },
        inline = {
          adapter = {
            name = 'ollama',
            model = 'qwen3.8:latest',
          },
        },
        background = {
          adapter = {
            name = "ollama",
            model = "qwen3.8:latest",
          },
          chat = {
            opts = {
              enabled = true,
            },
            callbacks = {
              ["on_ready"] = {
                actions = {
                  {
                    path = "interactions.background.builtin.chat_make_title",
                  },
                },
              },
            },
          },
          gates = {
            judge = {
              adapter = {
                name = "ollama",
                model = "gpt-oss-safeguard:20b",
              },
              opts = {
                system_prompt = function(default)
                  return default
                    .. '\n\nYour reply must be a JSON object with exactly two fields: "safe" (a boolean: true if the action is safe to run without asking the user, false if the user must approve it) and "reason" (a short string explaining the verdict). Always include both "safe" and "reason".'
                end,
              },
            },
          },
        },
      },
      adapters = {
        acp = {
          opts = {
            show_presets = false,
          },
          claude_code = function()
            return require("codecompanion.adapters").extend("claude_code", {
              defaults = {
                mcpServers = "inherit_from_config",
              },
            })
          end,
          codex = function()
            return require("codecompanion.adapters").extend("codex", {
              defaults = {
                auth_method = "chat-gpt",
              },
            })
          end,
        },
        http = {
          opts = {
            show_presets = false,
          },
          -- openai = function()
          --   return require('codecompanion.adapters').extend('openai', {})
          -- end,
          -- copilot = function()
          --   return require('codecompanion.adapters').extend('copilot', {
          --     schema = {
          --       model = {
          --         default = "claude-haiku-4.5",
          --       }
          --     }
          --   })
          -- end,
          ollama = function()
            return require('codecompanion.adapters').extend('ollama', {
              env = {
                url = "http://localhost:11434",
              },
            })
          end,
        },
      },
      rules = {
        opts = {
          chat = {
            enabled = function(chat) return chat.adapter.type == "http" end,
          },
        },
      },
      prompt_library = {
        ["Local Agent (qwen3.8)"] = {
          interaction = "chat",
          description = "Agentic chat on qwen3.8 with ~/.claude skills, auto-approved in cwd",
          opts = {
            adapter = {
              name = "ollama",
              model = "qwen3.8:latest",
            },
            approval_mode = "auto",
          },
          tools = { "agent", "web_search", "fetch_webpage" },
          skills = { "claude-skills" },
          rules = { "default" },
        },
      },
      skills = {
        dirs = {
          -- defaults, repeated in case setting `dirs` replaces them rather than merging
          "~/.config/codecompanion/skills",
          ".codecompanion/skills",
          "~/.agents/skills",
          "~/.claude/skills",
          ".claude/skills",
          "~/.claude/plugins/cache/orm-claude-dev-marketplace",
        },
        ["claude-skills"] = {
          description = "Skills in ~/.claude/skills",
          skills = {
            "chezmoi",
            "oreilly-engineering",
            "python-staff-engineer",
            "session-context",
          },
        },
      },
      extensions = {
        history = {
          enabled = true,
          opts = {
            title_generation_opts = {
              adapter = "ollama",
              model = "qwen3.8:latest",
            },
          }
        },
        mcphub = {
          callback = "mcphub.extensions.codecompanion",
          opts = {
            show_result_in_chat = true, -- Show mcp tool results in chat
            make_vars = false,          -- Convert resources to #variables
            make_slash_commands = true, -- Add prompts as /slash commands
          }
        },
        -- vectorcode = {
        --   opts = {
        --     tool_group = {
        --       enabled = true,
        --     }
        --   },
        -- }
      },
    })
    utils.prepare_module('telescope', function(telescope) telescope.load_extension('codecompanion') end)
  end
}
