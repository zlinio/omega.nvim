-- Keep installation and activation scoped to the languages configured here.
local servers = {
  "ts_ls",
  "eslint",
  "rust_analyzer",
  "zls",
  "html",
  "pyright",
  "ruff",
}

return {
  "neovim/nvim-lspconfig",
  version = "*",
  -- Opening an unrelated file must not start the language-tooling stack.
  ft = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "go",
    "gomod",
    "gowork",
    "gotmpl",
    "rust",
    "zig",
    "zir",
    "html",
    "python",
  },
  dependencies = {
    "saghen/blink.cmp",
    "mason-org/mason.nvim",
    {
      "mason-org/mason-lspconfig.nvim",
      version = "*",
      build = false,
    },
  },
  config = function()
    require("omega.lsp").setup()

    require("mason-lspconfig").setup({
      ensure_installed = servers,
      automatic_enable = servers,
    })

    -- Mason builds gopls from source; keep the existing prebuilt binary.
    vim.lsp.enable("gopls")
  end,
}
