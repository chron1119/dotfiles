return {
  settings = {
    pyright = {
      -- using Ruff's import organaizer
      disableOrgnizeImports = true,
    },
    python = {
      analysis = {
        -- Ignore all files for analysis to exclusively use Ruff for linting
        ignore = { "*" },
      },
    },
  },
}
