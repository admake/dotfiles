return {
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "LspAttach",
    priority = 1000,
    opts = {
      -- Стиль плашек со скруглёнными краями (под ваш winborder = "rounded")
      preset = "modern",
      -- Прозрачный фон под тему rose-pine
      transparent_bg = true,
      options = {
        -- Показывать источник ошибки (например, ruff, rumdl, yamllint)
        show_source = {
          enabled = true,
          if_many = false,
        },
        -- Многострочный вывод длинных сообщений без обрезки за краем экрана
        multilines = {
          enabled = true,
          always_show = false,
        },
        -- Показывать все ошибки на текущей строке, а не только первую
        show_all_diags_on_cursorline = true,
      },
    },
    config = function(_, opts)
      require("tiny-inline-diagnostic").setup(opts)
      -- Отключаем стандартный virtual_text, чтобы сообщения не дублировались
      vim.diagnostic.config({ virtual_text = false })
    end,
  },

  -- Гарантируем, что LazyVim не включит стандартный virtual_text поверх плагина
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = false,
      },
    },
  },
}
