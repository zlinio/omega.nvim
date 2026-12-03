return {
  "stevearc/conform.nvim",
  version = "*",
  event = "BufWritePre",
  cmd = { "ConformInfo" },
  dependencies = { "mason-org/mason.nvim" },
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
    local web_formatters = { "oxfmt", "prettier", stop_after_first = true }

    return {
      formatters_by_ft = {
        javascript = web_formatters,
        javascriptreact = web_formatters,
        typescript = web_formatters,
        typescriptreact = web_formatters,
        json = web_formatters,
        jsonc = web_formatters,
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
        -- Prefer project tools and reject PATH fallbacks to avoid version mismatches.
        oxfmt = {
          command = util.from_node_modules("oxfmt"),
          condition = function(self, ctx)
            return self.command(self, ctx) ~= "oxfmt"
          end,
          args = { "--stdin-filepath", "$FILENAME" },
          cwd = util.root_file({ ".oxfmtrc.json", ".oxfmtrc.jsonc", "package.json" }),
        },
        prettier = {
          command = util.from_node_modules("prettier"),
          condition = function(self, ctx)
            return self.command(self, ctx) ~= "prettier"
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
}
