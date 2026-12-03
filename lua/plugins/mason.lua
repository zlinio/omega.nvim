return {
  {
    "mason-org/mason.nvim",
    version = "*",
    lazy = false,
    build = false,
    keys = {
      {
        "<leader>m",
        "<cmd>Mason<CR>",
        desc = "Manage development tools",
      },
    },
    opts = {
      pip = {
        install_args = { "--only-binary=:all:" },
      },
      ui = {
        border = "rounded",
      },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    version = "*",
    lazy = true,
    build = false,
  },
}
