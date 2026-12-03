return {
  "lewis6991/gitsigns.nvim",
  version = "*",
  event = { "BufReadPre", "BufNewFile" },
  build = false,
  opts = {
    preview_config = {
      border = "rounded",
    },
    on_attach = function(bufnr)
      local gitsigns = require("gitsigns")

      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
      end

      for key, direction in pairs({ ["]c"] = "next", ["[c"] = "prev" }) do
        map("n", key, function()
          if vim.wo.diff then
            -- Native diff motion also supports counts such as 3]c.
            vim.cmd.normal({ vim.v.count1 .. key, bang = true })
          else
            gitsigns.nav_hunk(direction, { count = vim.v.count1 })
          end
        end, direction == "next" and "Next Git hunk" or "Previous Git hunk")
      end

      map("n", "<leader>ghp", gitsigns.preview_hunk, "Preview Git hunk")
      map("n", "<leader>ghs", gitsigns.stage_hunk, "Stage or unstage Git hunk")
      map("n", "<leader>ghr", gitsigns.reset_hunk, "Reset Git hunk")

      map("x", "<leader>ghs", function()
        gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Stage or unstage selected lines")

      map("x", "<leader>ghr", function()
        gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Reset selected lines")

      map("n", "<leader>ghb", function()
        gitsigns.blame_line({ full = true })
      end, "Show Git blame for current line")
    end,
  },
}
