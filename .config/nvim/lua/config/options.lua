-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Принудительно включаем truecolor (особенно важно для удалённых сессий :connect, где $TERM=unknown)
vim.opt.termguicolors = true

-- Default clipboard buffer
vim.opt.clipboard = ""

--
vim.o.winborder = "rounded"

--  Орфография
vim.opt.spelllang = { "en_us", "ru" } -- языки для проверки орфографии

-- Настройка langmap для русской раскладки
-- local function escape(str)
--   return str:gsub('([\\;," ])', "\\%1")
-- end
-- local ru = "ёйцукенгшщзхъфывапролджэячсмитьбю."
--   .. "ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ,"
-- local en = "`qwertyuiop[]asdfghjkl;'zxcvbnm,./" .. '~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>?'
-- vim.opt.langmap = escape(ru) .. ";" .. escape(en)

--------------------------------------------------------------------------------
-- АВТОМАТИЧЕСКАЯ РАСКЛАДКА ДЛЯ КОМАНДНОГО РЕЖИМА (:)
--------------------------------------------------------------------------------

local ru_str =
  "ёйцукенгшщзхъфывапролджэячсмитьбюЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ"
local en_str = "`qwertyuiop[]asdfghjkl;'zxcvbnm,." .. '~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>'

-- Безопасно разбиваем UTF-8 строки на отдельные символы
local ru_chars = {}
for char in ru_str:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
  table.insert(ru_chars, char)
end

local en_chars = {}
for char in en_str:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
  table.insert(en_chars, char)
end

-- Создаем карту соответствий
local ru_to_en = {}
for i = 1, #ru_chars do
  ru_to_en[ru_chars[i]] = en_chars[i]
end

-- Регистрируем маппинги для командного режима
for ru_char, en_char in pairs(ru_to_en) do
  vim.keymap.set("c", ru_char, function()
    -- Проверяем, что мы находимся именно в режиме ввода команд (:), а не поиска (/ или ?)
    if vim.fn.getcmdtype() == ":" then
      local cmdline = vim.fn.getcmdline()

      -- Шаблон "терминаторов" команды. Если в строке уже есть пробел, слэш,
      -- кавычка, восклицательный знак или пайп — значит, имя команды закончено
      -- и начались её аргументы. Перевод отключается.
      if not cmdline:match('[ /\\?!"|]') then
        return en_char
      end
    end
    -- Во всех остальных случаях возвращаем родной русский символ
    return ru_char
  end, { expr = true, replace_keycodes = false })
end

-- Нативное отслеживание изменений файлов на диске (Neovim 0.13+ FSEvents)
vim.opt.autoread = true

-- Запрашивать подтверждение вместо тихой перезаписи, если файл изменён и в Nvim, и на диске
vim.api.nvim_create_autocmd("FileChangedShell", {
  group = vim.api.nvim_create_augroup("native_autoread_notify", { clear = true }),
  callback = function()
    vim.notify("FileChanged", vim.log.levels.INFO)
  end,
})

-- Гарантируем поддержку UTF-8 (особенно важно при удалённом подключении по SSH на NAS)
if not (vim.env.LANG or ""):lower():match("utf%-?8") then
  vim.env.LANG = "en_US.UTF-8"
  vim.env.LC_ALL = "en_US.UTF-8"
end

-- Добавляем /usr/local/bin в PATH для удалённых хостов (Synology DSM)
if vim.env.SSH_CONNECTION and not (vim.env.PATH or ""):find("/usr/local/bin", 1, true) then
  vim.env.PATH = "/usr/local/bin:" .. (vim.env.PATH or "")
end

-- In case you don't want to use `:LazyExtras`,
-- then you need to set the option below.
vim.g.lazyvim_picker = "fzf"

vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0

-- Компактный интерфейс и базовый шрифт при запуске из браузера (Firenvim)
if vim.g.started_by_firenvim then
  vim.opt.guifont = "Iosevka Nerd Font:h16"
  vim.opt.laststatus = 0
  vim.opt.number = false
  vim.opt.relativenumber = false
  vim.opt.signcolumn = "no"
  vim.opt.wrap = true
  vim.opt.linebreak = true
end
