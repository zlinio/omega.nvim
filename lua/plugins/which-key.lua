return {
  {
    "folke/which-key.nvim",
    version = "*",
    event = "VeryLazy",
    build = false,
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ keys = "<leader>", mode = "n" })
        end,
        desc = "Show leader keymaps",
      },
    },
    opts = {
      preset = "modern",
      delay = 300,
      win = {
        border = "rounded",
      },
      spec = {
        { "<leader>c", group = "Code" },
        { "<leader>g", group = "Git" },
        { "<leader>gh", group = "Git hunks", mode = { "n", "x" } },
        { "<leader>r", group = "Refactor" },
        { "<leader>t", group = "Terminal" },
        { "<leader>u", group = "Toggles" },
        { "<leader>x", group = "Diagnostics" },
        { "gs", group = "Surround", mode = { "n", "x" } },
      },
    },
  },
}
