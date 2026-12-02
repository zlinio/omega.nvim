return {
  {
    "tpope/vim-fugitive",
    build = false,
    cmd = {
      "Git",
      "G",
      "Gdiffsplit",
      "Gvdiffsplit",
      "Gclog",
      "Gllog",
      "Gedit",
      "Gread",
      "Gwrite",
    },
    ft = { "gitcommit", "gitrebase" },
    keys = {
      {
        "<leader>gg",
        "<cmd>Git<CR>",
        desc = "Git status",
      },
      {
        "<leader>gd",
        "<cmd>Gvdiffsplit<CR>",
        desc = "Git diff current file",
      },
      {
        "<leader>gb",
        "<cmd>Git blame<CR>",
        desc = "Git blame current file",
      },
      {
        "<leader>gl",
        "<cmd>Git log --oneline --graph --decorate<CR>",
        desc = "Git commit history",
      },
    },
  },
}
