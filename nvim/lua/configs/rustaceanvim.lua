local mason_registry = require("mason-registry")
---get binary path install by mason
---@param lsp_name string
---@param bin_name string
---@return string
local function get_mason_lsp_bin_path(lsp_name, bin_name)
  local is_win32 = vim.fn.has("win32") == 1
  if is_win32 then
    return mason_registry.get_package(lsp_name):get_install_path() .. "/" .. bin_name
  else
    return vim.fn.stdpath("data") .. "/mason/bin/" .. bin_name
  end
end

local lsp_format = require("lsp_utils").lsp_format
local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- rustaceanvim
vim.g.rustaceanvim = {
  server = {
    cmd = function()
      local lsp_name = "rust-analyzer"
      local ra_bin = mason_registry.is_installed(lsp_name) and get_mason_lsp_bin_path(lsp_name, lsp_name)
        or "rust-analyzer"
      return { ra_bin }
    end,
    on_attach = function(client, bufnr)
      if client.supports_method("textDocument/formatting") then
        vim.keymap.set("n", "<space>f", function()
          lsp_format(bufnr)
        end, { buffer = bufnr, desc = "lsp: Format" })
      end
      if client.supports_method("textDocument/rangeFormatting") then
        vim.keymap.set("x", "<space>f", function()
          lsp_format(bufnr)
        end, { buffer = bufnr, desc = "lsp: Format" })
      end
    end,
    capabilities = capabilities,
  },
}
