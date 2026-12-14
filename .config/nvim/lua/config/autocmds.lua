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

-- Включаем подсветку Markdown для текстовых полей браузера в Firenvim
if vim.g.started_by_firenvim then
  vim.api.nvim_create_autocmd("BufEnter", {
    group = vim.api.nvim_create_augroup("firenvim_markdown", { clear = true }),
    pattern = "*.txt",
    callback = function()
      vim.bo.filetype = "markdown"
    end,
  })
end

-- Адаптивный размер Iosevka Nerd Font под размеры формы на странице в Firenvim
if vim.g.started_by_firenvim then
  local current_size = 16

  local function fit_firenvim_font()
    -- Оцениваем габариты фрейма в пикселях через текущую сетку и размер шрифта
    local est_w = vim.o.columns * current_size * 0.52
    local est_h = vim.o.lines * current_size * 1.25

    -- Подбираем более крупный кегль под ширину и высоту поля
    local by_width = math.floor(est_w / 26)
    local by_height = math.floor(est_h / 5.5)
    local target = math.max(13, math.min(20, math.min(by_width, by_height)))

    -- Меняем guifont только при реальном изменении, чтобы не зациклить VimResized
    if target ~= current_size then
      current_size = target
      vim.opt.guifont = string.format("Iosevka Nerd Font:h%d", target)
    end
  end

  vim.api.nvim_create_autocmd({ "UIEnter", "VimResized" }, {
    group = vim.api.nvim_create_augroup("firenvim_adaptive_font", { clear = true }),
    callback = function()
      vim.schedule(fit_firenvim_font)
    end,
  })
end
