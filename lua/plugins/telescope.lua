local function project_root()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    path = vim.fn.getcwd()
  end

  -- Prefer repository/workspace roots; give language manifests equal priority.
  return vim.fs.root(path, {
    ".git",
    { "pnpm-workspace.yaml", "go.work" },
    { "package.json", "go.mod", "Cargo.toml", "build.zig", "pyproject.toml" },
  }) or vim.fn.getcwd()
end

return {
  "nvim-telescope/telescope.nvim",
  version = "*",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  keys = {
    {
      "<leader><space>",
      function()
        require("telescope.builtin").find_files({ cwd = project_root() })
      end,
      desc = "Find project files",
    },
    {
      "<leader>/",
      function()
        require("telescope.builtin").live_grep({ cwd = project_root() })
      end,
      desc = "Search project contents",
    },
    {
      "<leader>b",
      "<cmd>Telescope buffers<CR>",
      desc = "Find open buffers",
    },
    {
      "<leader>o",
      "<cmd>Telescope oldfiles<CR>",
      desc = "Find recent files",
    },
    {
      "<leader>xx",
      "<cmd>Telescope diagnostics<CR>",
      desc = "Find diagnostics in all buffers",
    },
    {
      "<leader>xd",
      function()
        require("telescope.builtin").diagnostics({ bufnr = 0 })
      end,
      desc = "Find diagnostics in current buffer",
    },
  },
  opts = {
    defaults = {
      -- Keep Telescope's relative paths and add to its built-in icon separator.
      path_display = function(opts, path)
        local display = require("telescope.utils").transform_path(
          vim.tbl_extend("force", opts, { path_display = {} }),
          path
        )
        return opts.disable_devicons and display or (" " .. display)
      end,
      vimgrep_arguments = {
        "rg",
        "--color=never",
        "--no-heading",
        "--with-filename",
        "--line-number",
        "--column",
        "--smart-case",
        "--hidden",
        "--no-require-git",
        "--glob",
        "!.git",
        "--glob",
        "!node_modules",
      },
    },
    pickers = {
      find_files = {
        find_command = {
          "rg",
          "--files",
          "--hidden",
          "--no-require-git",
          "--glob",
          "!.git",
          "--glob",
          "!node_modules",
        },
      },
    },
  },
}
