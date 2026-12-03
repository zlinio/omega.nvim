return {
  "sindrets/diffview.nvim",
  build = false,
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    {
      "<leader>gd",
      "<cmd>DiffviewOpen<CR>",
      desc = "Git changes",
    },
    {
      "<leader>gD",
      "<cmd>DiffviewOpen --cached<CR>",
      desc = "Git staged changes",
    },
    {
      "<leader>gf",
      "<cmd>DiffviewFileHistory %<CR>",
      desc = "Git current file history",
    },
  },
  opts = {
    enhanced_diff_hl = true,
    view = {
      default = { winbar_info = true },
      file_history = { winbar_info = true },
    },
    file_panel = {
      listing_style = "list",
      win_config = {
        width = 36,
        win_opts = { winbar = "%=Source Control%=" },
      },
    },
    hooks = {
      view_enter = function()
        vim.cmd("wincmd =")
      end,
      diff_buf_win_enter = function()
        -- Preserve Diffview's revision label when lualine renders the winbar.
        vim.w.omega_diff_label = vim.wo.winbar
        vim.wo.relativenumber = false
        vim.wo.foldenable = false
        vim.wo.winfixwidth = false
        vim.opt_local.fillchars:append({ diff = "╱" })
        vim.cmd("wincmd =")
      end,
    },
    keymaps = {
      view = {
        { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close diff view" } },
      },
      file_panel = {
        { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close diff view" } },
      },
      file_history_panel = {
        { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close file history" } },
      },
    },
  },
  config = function(_, opts)
    require("diffview").setup(opts)
    -- Equalize only Diffview tabs; leave ordinary editor splits untouched.
    vim.api.nvim_create_autocmd("VimResized", {
      group = vim.api.nvim_create_augroup("OmegaDiffviewLayout", { clear = true }),
      callback = function()
        if require("diffview.lib").get_current_view() then
          vim.cmd("wincmd =")
        end
      end,
    })
  end,
}
