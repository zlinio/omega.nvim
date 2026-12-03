return {
  "mason-org/mason.nvim",
  version = "*",
  cmd = {
    "Mason",
    "MasonInstall",
    "MasonUninstall",
    "MasonUninstallAll",
    "MasonLog",
    "MasonUpdate",
  },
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
      icons = {
        package_installed = "◍ ",
        package_pending = "◍ ",
        package_uninstalled = "◍ ",
      },
    },
  },
}
