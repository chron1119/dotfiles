local M = {}

M.lsp_format = function(bufnr)
  vim.lsp.buf.format({
    filter = function(client)
      local list = { "null-ls", "rust-analyzer", "ruff" }
      for _, m in ipairs(list) do
        if m == client.name then
          return true
        end
      end
      return false
    end,
    bufnr = bufnr,
  })
end

M.on_attach_format = function(client, bufnr)
  if client.supports_method("textDocument/formatting") then
    vim.keymap.set("n", "<space>f", function()
      M.lsp_format(bufnr)
    end, { buffer = bufnr, desc = "lsp: Format" })
  end
  if client.supports_method("textDocument/rangeFormatting") then
    vim.keymap.set("x", "<space>f", function()
      vim.lsp.buf.format({ bufnr = vim.api.nvim_get_current_buf() })
    end, { buffer = bufnr, desc = "lsp: Format" })
  end
end

return M
