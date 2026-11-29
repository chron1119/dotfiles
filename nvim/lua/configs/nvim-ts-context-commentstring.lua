require("ts_context_commentstring").setup({
  enable_autocmd = false,
})

-- 組み込みのコメント機能（gc）で、カーソル位置の文脈（JSX や Vue のテンプレートなど）に応じた commentstring を使う
local get_option = vim.filetype.get_option
---@diagnostic disable-next-line: duplicate-set-field
vim.filetype.get_option = function(filetype, option)
  return option == "commentstring" and require("ts_context_commentstring.internal").calculate_commentstring()
    or get_option(filetype, option)
end
