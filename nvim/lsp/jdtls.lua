require("java").setup({})
require("configs.nvim-java").keymap()
vim.api.nvim_create_autocmd({ "FileType" }, {
  group = vim.api.nvim_create_augroup("MyJavaSetup", {}),
  pattern = "java",
  callback = function()
    require("java").setup()
  end,
  once = true,
})
return {
  on_attach = require("configs.nvim-java").on_attach,
}
