return {
  "saghen/blink.cmp",
  version = "1.*",
  build = false,
  event = "InsertEnter",
  opts = function()
    local completion = require("omega.completion")
    return {
      keymap = {
        preset = "default",
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      fuzzy = {
        implementation = "lua",
      },
      cmdline = {
        completion = {
          menu = { auto_show = false },
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        providers = {
          lsp = {
            transform_items = completion.transform_items,
          },
        },
      },
      completion = {
        menu = {
          auto_show = completion.auto_show,
          border = "rounded",
          min_width = 28,
          draw = {
            gap = 2,
            -- Keep every part of the selected item readable on its bright background.
            cursorline_priority = 30000,
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 300,
          window = {
            border = "rounded",
          },
        },
      },
      signature = {
        enabled = true,
        window = {
          border = "rounded",
        },
      },
    }
  end,
}
