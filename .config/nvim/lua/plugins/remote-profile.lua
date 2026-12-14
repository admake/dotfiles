-- Облегчённый профиль для удалённых хостов (Synology NAS по :connect)
local is_remote = vim.env.SSH_CONNECTION ~= nil

if not is_remote then
  return {}
end

return {
  -- Встроенная тема "default" в Neovim 0.13 сама меняет палитру при смене vim.o.background
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "default",
    },
  },
  { "rose-pine/neovim", name = "rose-pine", enabled = false },
  { "f-person/auto-dark-mode.nvim", enabled = false },

  -- Отключаем автоустановку и запуск LSP/линтеров/форматтеров
  { "WhoIsSethDaniel/mason-tool-installer.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  { "mason-org/mason.nvim", enabled = false },
  { "neovim/nvim-lspconfig", enabled = false },
  { "mfussenegger/nvim-lint", enabled = false },
  { "stevearc/conform.nvim", enabled = false },
  { "rachartier/tiny-inline-diagnostic.nvim", enabled = false },

  -- Отключаем Obsidian, Markdown-рендеринг и заметки
  { "obsidian-nvim/obsidian.nvim", enabled = false },
  { "MeanderingProgrammer/render-markdown.nvim", enabled = false },
  { "bullets-vim/bullets.vim", enabled = false },

  -- Отключаем десктопные и тяжёлые UI-плагины
  { "glacambre/firenvim", enabled = false },
  { "sphamba/smear-cursor.nvim", enabled = false },
  { "hedyhli/outline.nvim", enabled = false },
  { "smjonas/inc-rename.nvim", enabled = false },
  { "olimorris/codecompanion.nvim", enabled = false },
}
