-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Автоматически добавляет дату "📅 ГГГГ-ММ-ДД " после ввода "- [ ] " в markdown
vim.api.nvim_create_autocmd("TextChangedI", {
  group = vim.api.nvim_create_augroup("obsidian_task_date", { clear = true }),
  pattern = { "*.md" },
  callback = function()
    local line = vim.api.nvim_get_current_line()
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))

    -- Проверяем, что прямо перед курсором находится "- [ ] " (6 символов)
    if col >= 6 and line:sub(col - 5, col) == "- [ ] " then
      local date = os.date("📅 %Y-%m-%d ")
      -- Вставляем текст напрямую в буфер без использования регистров
      vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col, { date })
      -- Сдвигаем курсор в конец вставленной даты (учитывая байтовую длину UTF-8 эмодзи)
      vim.api.nvim_win_set_cursor(0, { row, col + #date })
    end
  end,
})

-- Синхронизация светлой/тёмной темы (background) с удалённым сервером при работе по :connect
vim.api.nvim_create_autocmd("OptionSet", {
  group = vim.api.nvim_create_augroup("sync_remote_background", { clear = true }),
  pattern = "background",
  callback = function()
    -- Если мы подключены к удалённому серверу, передаём ему новое значение background
    if vim.env.SSH_CONNECTION then
      vim.cmd("colorscheme default")
    end
  end,
})
