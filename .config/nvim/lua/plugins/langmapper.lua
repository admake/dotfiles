return {
  "Wansmer/langmapper.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    local lm = require("langmapper")
    lm.setup({
      map_all_ctrl = true,
      default_layout = [[ABCDEFGHIJKLMNOPQRSTUVWXYZ<>:"{}~?abcdefghijklmnopqrstuvwxyz,.;'[]`/]],
      layouts = {
        ru = {
          id = "com.apple.keylayout.RussianWin",
          layout = [[ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯБЮЖЭХЪЁ,фисвуапршолдьтщзйкыегмцчнябюжэхъё.]],
        },
      },
    })

    lm.hack_get_keymap()

    -- Допереводим все отложенные маппинги плагинов после загрузки LazyVim
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      once = true,
      callback = function()
        lm.automapping({ global = true, buffer = false })
      end,
    })

    -- Допереводим локальные маппинги буфера при подключении LSP (gd, gr, <leader>ca и др.)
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
