return {
  "stevearc/oil.nvim",
  lazy = false,
  keys = {
    -- Открыть директорию текущего файла (работает и на кириллице через langmapper)
    { "-", "<cmd>Oil<cr>", desc = "Open parent directory" },
  },
  opts = {
    default_file_explorer = true,
    delete_to_trash = true, -- удаление в Корзину macOS вместо rm -rf
    skip_confirm_for_simple_edits = true, -- не спрашивать подтверждение при простом переименовании
    view_options = {
      show_hidden = true, -- показывать dotfiles (.gitignore, .env и т.д.)
    },
    float = {
      padding = 2,
      max_width = 90,
      max_height = 30,
    },
  },
}
