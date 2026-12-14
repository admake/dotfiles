--- Firenvim editing mode in browser
--- Режим редактирования текста в браузере (Firenvim)
local is_firenvim = vim.g.started_by_firenvim == true

return {
  {
    "glacambre/firenvim",
    lazy = not vim.g.started_by_firenvim,
    build = function()
      vim.fn["firenvim#install"](0)
    end,
    config = function()
      vim.g.firenvim_config = {
        globalSettings = { alt = "all" },
        localSettings = {
          [".*"] = {
            takeover = "always",
          },
        },
      }
    end,
  },
  -- Отключаем всплывающие окна noice.nvim в узком фрейме браузера
  {
    "folke/noice.nvim",
    cond = not is_firenvim,
  },
  -- Отключаем всплывающие уведомления snacks.nvim в браузере
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      if is_firenvim then
        opts.notifier = { enabled = false }
        opts.statuscolumn = { enabled = false }
      end
    end,
  },
}
