local conform = require("conform")

-- none-ls で使っていた prettier の対象（既定のファイルタイプと toml）
local prettier_filetypes = {
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "vue",
  "css",
  "scss",
  "less",
  "html",
  "json",
  "jsonc",
  "yaml",
  "markdown",
  "graphql",
  "handlebars",
  "svelte",
  "astro",
  "htmlangular",
  "toml",
}

local formatters_by_ft = {
  lua = { "stylua" },
}
for _, ft in ipairs(prettier_filetypes) do
  formatters_by_ft[ft] = { "prettier" }
end

conform.setup({
  formatters_by_ft = formatters_by_ft,
  -- フォーマッタを指定していないファイルタイプ（Python、Rust、Go など）は LSP で整形する
  default_format_opts = {
    lsp_format = "fallback",
  },
})

-- ビジュアルモードでは選択範囲だけを整形する
vim.keymap.set({ "n", "x" }, "<space>f", function()
  conform.format({ async = true })
end, { desc = "conform: Format" })
