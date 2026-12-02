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
        desc = "Manage language servers",
      },
    },
    opts = {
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
