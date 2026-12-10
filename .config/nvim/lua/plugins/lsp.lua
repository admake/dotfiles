return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rumdl = {
          -- Отдаем форматирование в conform.nvim (цепочка prettierd -> rumdl),
          -- оставляя за LSP только подсветку ошибок и Code Actions
          on_attach = function(client)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        -- Shell
        "bash-language-server",
        "shellcheck",
        "shfmt",
        -- Lua / Vim
        "lua-language-server",
        "stylua",
        "vim-language-server",
        "vint",
        -- Web / JSON / YAML / XML
        "prettierd",
        "eslint_d",
        "json-lsp",
        "jq",
        "yaml-language-server",
        "yamllint",
        "xmlformatter",
        -- Markdown
        "marksman",
        "rumdl",
        -- Python
        "pyright",
        "ruff",
        -- Docker & Misc
        "dockerfile-language-server",
        "docker-compose-language-service",
        "hadolint",
        "editorconfig-checker",
      },
      auto_update = false,
      run_on_start = true,
      start_delay = 1000,
    },
  },
  { "bullets-vim/bullets.vim", ft = { "markdown", "text" } },
}
