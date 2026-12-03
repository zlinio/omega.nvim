return {
  on_init = function(client)
    -- Pyright owns hover documentation when both Python servers are attached.
    client.server_capabilities.hoverProvider = false
  end,
}
