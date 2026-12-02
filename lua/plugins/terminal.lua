return {
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    build = false,
    cmd = { "ToggleTerm", "TermExec", "TermSelect" },
    keys = {
      {
        "<leader>tt",
        "<cmd>ToggleTerm<CR>",
        desc = "Toggle terminal",
      },
      {
        [[<C-\>]],
        mode = { "n", "i" },
        desc = "Toggle terminal",
      },
    },
    opts = {
      open_mapping = [[<C-\>]],
      direction = "float",
      shade_terminals = false,
      float_opts = {
        border = "rounded",
      },
      on_open = function(term)
        -- Keep a single Escape available to terminal applications.
        vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], {
          buffer = term.bufnr,
          desc = "Exit terminal mode",
        })
      end,
    },
  },
}
