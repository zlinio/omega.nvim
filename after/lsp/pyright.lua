return {
  settings = {
    pyright = {
      -- Ruff supplies the import actions.
      disableOrganizeImports = true,
    },
    python = {
      analysis = {
        typeCheckingMode = "basic",
      },
    },
  },
}
