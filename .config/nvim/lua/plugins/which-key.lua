return {
  "folke/which-key.nvim",
  opts = {
    filter = function(mapping)
      -- Скрываем из визуального меню which-key маппинги, содержащие кириллицу
      return not mapping.lhs:match("[а-яА-ЯёЁ]")
    end,
  },
}
