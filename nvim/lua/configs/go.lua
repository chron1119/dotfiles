local go = require("go")

go.setup({
  -- capabilities は nvim-lspconfig.lua の vim.lsp.config("*") で設定している
  lsp_cfg = true,
  trouble = true,
  luasnip = true,
})

local fmt_sync_grp = vim.api.nvim_create_augroup("my_fmt_syncgrp", {})
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function()
    require("go.format").goimports()
  end,
  group = fmt_sync_grp,
})
