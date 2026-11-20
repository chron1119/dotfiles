return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      require("configs.which_key")
    end,
  },
  {
    "kylechui/nvim-surround",
    version = "*", -- Use for stability; omit to use `main` branch for the latest features
    event = "VeryLazy",
    config = true,
  },
  -- "rhysd/clever-f.vim",
  {
    "smoka7/hop.nvim",
    version = "v2",
    config = function()
      require("configs.hop")
    end,
  },
  {
    "kevinhwang91/nvim-hlslens",
    -- 通常起動では起動時に読み込み、検索レンズを常に有効にする。VSCode では keys で遅延読み込み
    lazy = require("utils").is_vscode(),
    config = true,
    keys = {
      {
        "<leader>L",
        function()
          vim.schedule(function()
            if require("hlslens").exportLastSearchToQuickfix() then
              vim.cmd("cw")
            end
          end)
          return ":noh<CR>"
        end,
        mode = { "n", "x" },
        expr = true,
      },
    },
  },
  "haya14busa/vim-asterisk",
}
