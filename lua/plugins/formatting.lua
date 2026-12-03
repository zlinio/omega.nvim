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
      local util = require("conform.util")
      local find_oxfmt = util.find_executable({
        "node_modules/.bin/oxfmt",
      }, "oxfmt")
      local find_prettier = util.find_executable({
        "node_modules/.bin/prettier",
      }, "prettier")

      return {
        formatters_by_ft = {
          javascript = { "oxfmt", "prettier", stop_after_first = true },
          javascriptreact = { "oxfmt", "prettier", stop_after_first = true },
          typescript = { "oxfmt", "prettier", stop_after_first = true },
          typescriptreact = { "oxfmt", "prettier", stop_after_first = true },
          json = { "oxfmt", "prettier", stop_after_first = true },
          jsonc = { "oxfmt", "prettier", stop_after_first = true },
          go = { "gofmt" },
          rust = { "rustfmt" },
          zig = { "zigfmt" },
          html = {
            "oxfmt",
            "prettier",
            stop_after_first = true,
            lsp_format = "fallback",
          },
          python = { "ruff_format" },
        },
        default_format_opts = {
          lsp_format = "never",
          timeout_ms = 3000,
        },
        formatters = {
          -- Use the project's installations so formatting follows its toolchain.
          oxfmt = {
            command = find_oxfmt,
            args = { "--stdin-filepath", "$FILENAME" },
            cwd = util.root_file({ ".oxfmtrc.json", ".oxfmtrc.jsonc", "package.json" }),
            condition = function(self, ctx)
              return find_oxfmt(self, ctx) ~= "oxfmt"
            end,
          },
          prettier = {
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
