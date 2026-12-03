return {
  on_init = function(client)
    -- Conform owns formatting; retain lspconfig's source-action commands.
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
}
