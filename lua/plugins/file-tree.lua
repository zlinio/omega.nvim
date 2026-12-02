return {
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = true,
    build = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    init = function()
      -- Let nvim-tree handle directory buffers from the start.
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
    end,
    keys = {
      {
        "<leader>e",
        "<cmd>NvimTreeToggle<CR>",
        desc = "Toggle file tree",
      },
      {
        "<leader>E",
        "<cmd>NvimTreeFindFile<CR>",
        desc = "Reveal current file in tree",
      },
    },
    opts = {
      disable_netrw = true,
      hijack_netrw = false,
      sync_root_with_cwd = true,
      view = {
        width = 32,
      },
      renderer = {
        group_empty = true,
        highlight_git = "name",
        indent_markers = {
          enable = true,
        },
      },
      update_focused_file = {
        enable = true,
      },
      diagnostics = {
        enable = true,
        show_on_dirs = true,
      },
      filters = {
        dotfiles = false,
        git_ignored = true,
        custom = { "^\\.git$", "^node_modules$" },
      },
      on_attach = function(bufnr)
        local api = require("nvim-tree.api")
        api.map.on_attach.default(bufnr)

        -- Preserve Ctrl-k for moving between split windows.
        vim.keymap.del("n", "<C-k>", { buffer = bufnr })
        vim.keymap.set("n", "i", api.node.show_info_popup, {
          buffer = bufnr,
          desc = "Show file information",
        })
      end,
    },
  },
}
