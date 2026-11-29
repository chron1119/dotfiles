require("crates").setup({
  -- none-ls の代わりに、組み込みの LSP でコードアクションとホバーを提供する
  lsp = {
    enabled = true,
    actions = true,
    hover = true,
  },
  completion = {
    cmp = {
      enabled = true,
    },
  },
})
