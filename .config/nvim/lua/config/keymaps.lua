-- Копировать выделенное в системный буфер
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y', { desc = "Copy to System Clipboard" })
-- Вырезать выделенное в системный буфер
vim.keymap.set({ "n", "v" }, "<leader>d", '"+d', { desc = "Cut to System Clipboard" })
-- Вставить из системного буфера
vim.keymap.set({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from System Clipboard" })

-- Гарантированное отключение стандартных сплитов
-- vim.keymap.del("n", "<leader>|")
-- vim.keymap.del("n", "<leader>-")
-- vim.keymap.del("n", "<leader>_")

-- Встроенный Remote-SSH (Neovim 0.13+)
vim.keymap.set("n", "<leader>rc", ":connect ", { desc = "Remote: Connect to SSH host" })
vim.keymap.set("n", "<leader>rd", "<cmd>detach!<cr>", { desc = "Remote: Detach session" })
vim.keymap.set("n", "<leader>re", "<cmd>edit ~/.ssh/config<cr>", { desc = "Remote: Edit SSH config" })

-- Поиск по тексту в проекте через основной пикер fzf-lua
vim.keymap.set("n", "<leader>/", "<cmd>FzfLua live_grep<cr>", { desc = "Grep (Root Dir)" })

-- Очистка подсветки поиска и всех мультикурсоров (Neovim 0.13+) по Esc
vim.keymap.set("n", "<Esc>", function()
  vim.cmd("nohlsearch")
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "Clear search and multicursors" })

-- Перевод всех глобальных маппингов для русской раскладки (строго в самом конце файла)
require("langmapper").automapping({ global = true, buffer = false })
