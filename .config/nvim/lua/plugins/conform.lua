return {
  -- 1. Полностью отключаем markdownlint-cli2 из nvim-lint (работает rumdl)
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        markdown = {},
        sh = {}, -- bash-language-server уже запускает shellcheck сам
        bash = {},
      },
    },
  },

  -- 2. Настройка conform.nvim
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      -- Заменяем обычный prettier на быстрый демон prettierd во всех форматах, где LazyVim поставил prettier
      for ft, formatters in pairs(opts.formatters_by_ft or {}) do
        for i, fmt in ipairs(formatters) do
          if fmt == "prettier" then
            formatters[i] = "prettierd"
          end
        end
      end

      opts.formatters_by_ft = vim.tbl_deep_extend("force", opts.formatters_by_ft or {}, {
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        -- Python: быстрый форматтер + автоисправление импортов от ruff
        python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
        -- Markdown: сначала выравнивает prettierd, затем правила проверяет/правит rumdl
        markdown = { "prettierd", "rumdl" },
      })

      opts.formatters = vim.tbl_deep_extend("force", opts.formatters or {}, {
        shfmt = {
          -- Без -i и других printer-флагов, чтобы shfmt читал ~/.editorconfig
          args = { "-filename", "$FILENAME" },
        },
      })
    end,
  },
}
