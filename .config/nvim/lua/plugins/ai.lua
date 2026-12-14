return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    keys = {
      -- Открыть/скрыть окно чата
      { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "AI: Toggle Chat" },
      -- Отправить выделенный фрагмент кода напрямую в чат с Hermes
      { "<leader>ac", "<cmd>CodeCompanionChat Add<cr>", mode = "v", desc = "AI: Add Selection to Chat" },
      -- Палитра действий (промпты, контекст, объяснение кода)
      { "<leader>ap", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI: Actions Palette" },
    },
    opts = {
      adapters = {
        acp = {
          -- Подключаем локальный hermes cli с методом авторизации "custom"
          hermes = function()
            return require("codecompanion.adapters").extend("gemini_cli", {
              name = "hermes",
              formatted_name = "Hermes Agent",
              commands = {
                default = { "hermes", "acp" },
              },
              defaults = {
                auth_method = "custom",
              },
              env = {},
              handlers = {
                setup = function()
                  return true
                end,
              },
            })
          end,
        },
      },
      strategies = {
        chat = {
          adapter = "hermes",
          variables = {
            -- Ввод #buffer в чате откроет выбор открытых буферов через ваш fzf-lua
            ["buffer"] = {
              opts = {
                provider = "fzf_lua",
              },
            },
          },
        },
      },
      display = {
        action_palette = {
          provider = "fzf_lua",
        },
        chat = {
          window = {
            layout = "vertical",
            width = 0.38,
            border = "rounded",
          },
        },
      },
    },
  },
}
