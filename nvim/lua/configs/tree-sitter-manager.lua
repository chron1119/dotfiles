require("tree-sitter-manager").setup({
  auto_install = true,
  noauto_install = {
    "c",
    "go",
    "gotmpl",
    "javascript",
    "jsx",
    "lua",
    "markdown",
    "markdown_inline",
    "query",
    "tsx",
    "typescript",
    "vim",
    "vimdoc",
  },
})
