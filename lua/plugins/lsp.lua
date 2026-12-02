return {
  {
    "neovim/nvim-lspconfig",
    version = "*",
    ft = {
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "go",
      "gomod",
      "gowork",
      "gotmpl",
      "rust",
      "zig",
      "zir",
      "html",
      "python",
    },
    dependencies = {
      "saghen/blink.cmp",
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
    },
    config = function()
      vim.diagnostic.config({
        severity_sort = true,
        virtual_text = {
          spacing = 2,
          prefix = "●",
          source = "if_many",
        },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "",
            [vim.diagnostic.severity.WARN] = "",
            [vim.diagnostic.severity.INFO] = "",
            [vim.diagnostic.severity.HINT] = "󰌵",
          },
        },
        float = {
          border = "rounded",
          source = true,
        },
      })

      local group = vim.api.nvim_create_augroup("UserLsp", { clear = true })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = group,
        desc = "Set buffer-local language actions",
        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if not client then
            return
          end

          -- Use project formatting instead of the JS/TS language servers.
          if client.name == "ts_ls" or client.name == "eslint" then
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end

          -- Let Pyright handle Python hover documentation.
          if client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end

          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = event.buf, desc = desc })
          end

          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gr", vim.lsp.buf.references, "Find references")
          map("K", vim.lsp.buf.hover, "Show documentation")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code actions")
          map("<leader>d", vim.diagnostic.open_float, "Show diagnostics")

          if client.name == "ts_ls" then
            map("<leader>co", "<cmd>LspTypescriptSourceAction<CR>", "TypeScript source actions")
          end
        end,
      })

      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      vim.lsp.config("eslint", {
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
        settings = {
          format = false,
        },
      })

      vim.lsp.config("pyright", {
        settings = {
          pyright = {
            disableOrganizeImports = true,
          },
          python = {
            analysis = {
              typeCheckingMode = "basic",
            },
          },
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = {
          "ts_ls",
          "eslint",
          "rust_analyzer",
          "zls",
          "html",
          "pyright",
          "ruff",
        },
      })

      -- Mason builds gopls from source; keep the existing prebuilt binary.
      vim.lsp.enable("gopls")
    end,
  },
}
