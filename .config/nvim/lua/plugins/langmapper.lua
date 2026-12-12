return {
  "Wansmer/langmapper.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    local lm = require("langmapper")
    lm.setup({
      map_all_ctrl = true,
      -- Включаем автоматическую настройку встроенного langmap силами самого плагина
      use_layouts = { "ru" },
      default_layout = [[ABCDEFGHIJKLMNOPQRSTUVWXYZ<>:"{}~?abcdefghijklmnopqrstuvwxyz,.;'[]`/]],
      layouts = {
        ru = {
          id = "com.apple.keylayout.RussianWin",
          layout = [[ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯБЮЖЭХЪЁ,фисвуапршолдьтщзйкыегмцчнябюжэхъё.]],
        },
      },
    })

    lm.hack_get_keymap()

    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      once = true,
      callback = function()
        lm.automapping({ global = true, buffer = false })
      end,
    })

    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(ev)
        vim.schedule(function()
          if vim.api.nvim_buf_is_valid(ev.buf) then
            lm.automapping({ global = false, buffer = true })
          end
        end)
      end,
    })
  end,
}
