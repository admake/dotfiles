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
        -- Убираем fish_indent, добавляемый LazyVim по умолчанию
        fish = {},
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
        prettierd = {
          -- В буферах Firenvim файл оканчивается на .txt, поэтому явно задаём парсер markdown
          prepend_args = function(_, ctx)
            if vim.bo[ctx.buf].filetype == "markdown" and not ctx.filename:match("%.mdx?$") then
              return { "--stdin-filepath", "stdin.md" }
            end
            return {}
          end,
        },
      })

      -- Удаляем кастомные определения форматтеров из LazyVim lang.markdown,
      -- чтобы conform.nvim не проверял их в :ConformInfo
      opts.formatters["fish_indent"] = nil
      opts.formatters["markdown-toc"] = nil
      opts.formatters["markdownlint-cli2"] = nil
    end,
  },
}
