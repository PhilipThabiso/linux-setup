return {
  {
    "olimorris/codecompanion.nvim",
    version = "^19.0.0",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    keys = {
      { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "CodeCompanion: Toggle Chat" },
      { "<leader>ai", ":<C-u>'<,'>CodeCompanion<cr>",      mode = "v",          desc = "CodeCompanion: Inline" },
      { "<leader>ai", "<cmd>CodeCompanion<cr>",            mode = "n",          desc = "CodeCompanion: Inline" },
      { "<leader>ap", "<cmd>CodeCompanionActions<cr>",     mode = { "n", "v" }, desc = "CodeCompanion: Actions Menu" },
    },
    opts = {
      adapters = {
        openrouter = function()
          return require("codecompanion.adapters").extend("openai_compatible", {
            env = {
              url = "https://openrouter.ai/api",
              api_key = "OPENROUTER_API_KEY",
              chat_url = "/v1/chat/completions",
            },
            schema = {
              model = {
                default = "anthropic/claude-3.5-sonnet",
              },
            },
          })
        end,
      },
      strategies = {
        chat = {
          adapter = "openrouter",
          opts = {
            system_prompt = function()
              local cwd = vim.fn.getcwd()
              local paths = {
                cwd .. "/.codecompanion.yaml",
                cwd .. "/.cursorrules",
              }
              for _, path in ipairs(paths) do
                if vim.fn.filereadable(path) == 1 then
                  local lines = vim.fn.readfile(path)
                  return table.concat(lines, "\n")
                end
              end
              return "You are an expert developer. Adhere strictly to project conventions."
            end,
          },
        },
        inline = {
          adapter = "openrouter",
        },
        agent = {
          adapter = "openrouter",
          tools = {
            ["files"] = {
              opts = {
                require_approval = true,
              },
            },
            ["cmd_runner"] = {
              opts = {
                require_approval = true,
              },
            },
          },
        },
      },
    },
  },
}
