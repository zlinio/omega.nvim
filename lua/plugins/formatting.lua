return {
  {
    "stevearc/conform.nvim",
    version = "*",
    event = "BufWritePre",
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>f",
        function()
          require("conform").format({ async = true })
        end,
        mode = { "n", "x" },
        desc = "Format with project formatter",
      },
      {
        "<leader>uf",
        function()
          vim.b.format_on_save = vim.b.format_on_save ~= true
          local status = vim.b.format_on_save and "enabled" or "disabled"
          vim.notify("Format on save " .. status .. " for this buffer")
        end,
        desc = "Toggle format on save for current buffer",
      },
    },
    opts = function()
      local find_prettier = require("conform.util").find_executable({
        "node_modules/.bin/prettier",
      }, "prettier")

      return {
        formatters_by_ft = {
          javascript = { "prettier" },
          javascriptreact = { "prettier" },
          typescript = { "prettier" },
          typescriptreact = { "prettier" },
          json = { "prettier" },
          jsonc = { "prettier" },
          go = { "gofmt" },
          rust = { "rustfmt" },
          zig = { "zigfmt" },
          html = { "prettier", lsp_format = "fallback" },
          python = { "ruff_format" },
        },
        default_format_opts = {
          lsp_format = "never",
          timeout_ms = 3000,
        },
        formatters = {
          prettier = {
            -- Use the project's installation; never fall back to a global formatter.
            command = find_prettier,
            condition = function(self, ctx)
              return find_prettier(self, ctx) ~= "prettier"
            end,
          },
        },
        format_on_save = function(bufnr)
          if vim.b[bufnr].format_on_save ~= true then
            return
          end

          return {
            timeout_ms = 3000,
          }
        end,
      }
    end,
  },
}
