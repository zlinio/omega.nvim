return {
  {
    "lukas-reineke/indent-blankline.nvim",
    version = "*",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    build = false,
    opts = {
      indent = {
        char = "│",
        tab_char = "│",
      },
      -- Basic guides work without installing Tree-sitter parsers.
      scope = {
        enabled = false,
      },
      exclude = {
        filetypes = {
          "help",
          "lazy",
          "NvimTree",
          "TelescopePrompt",
          "TelescopeResults",
          "fugitive",
          "fugitiveblame",
        },
      },
    },
  },
}
