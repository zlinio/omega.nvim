return {
  {
    "OXY2DEV/markview.nvim",
    version = "*",
    -- Markview manages buffer attachment itself and loads after the theme.
    lazy = false,
    build = false,
    keys = {
      {
        "<leader>um",
        "<cmd>Markview toggle<CR>",
        ft = "markdown",
        desc = "Toggle Markdown preview",
      },
      {
        "<leader>uM",
        "<cmd>Markview splitToggle<CR>",
        ft = "markdown",
        desc = "Toggle Markdown split preview",
      },
    },
    opts = {
      preview = {
        filetypes = { "markdown" },
      },
    },
  },
}
