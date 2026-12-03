return {
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  settings = {
    -- Use ESLint for diagnostics and fixes, and Conform for formatting.
    format = false,
  },
  on_init = function(client)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
}
