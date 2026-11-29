local actions = require("telescope.actions")
local telescope = require("telescope")
local trouble = require("trouble.sources.telescope")
telescope.setup({
  defaults = {
    file_ignore_patterns = {
      -- 検索から除外するものを指定
      "^.git/",
      "^.cache/",
      "^Library/",
      "Parallels",
      "^Movies",
      "^Music",
    },
    vimgrep_arguments = {
      -- ripggrepコマンドのオプション
      "rg",
      "--color=never",
      "--no-heading",
      "--with-filename",
      "--line-number",
      "--column",
      "--smart-case",
      -- 隠しファイルは含め、.git と .gitignore の対象は除く
      "--hidden",
      "--glob",
      "!**/.git/*",
    },
    mappings = {
      i = {
        ["<C-h>"] = actions.which_key,
        ["<esc>"] = actions.close,
        ["<C-t>"] = trouble.open,
      },
      n = {
        ["<C-h>"] = actions.which_key,
        ["<C-t>"] = trouble.open,
      },
    },
  },
  extensions = {
    -- ソート性能を向上させるfzfを使う
    fzf = {
      fuzzy = true,
      override_generic_sorter = true,
      override_file_sorter = true,
      case_mode = "smart_case",
    },
  },
})
telescope.load_extension("fzf")

-- telescopeのキーマップ
local wk = require("which-key")
wk.add({
  { "<leader>/", ":Telescope live_grep<cr>", desc = "Live Grep Text" },
  {
    "<leader>?",
    function()
      require("telescope.builtin").live_grep({ additional_args = { "--no-ignore" } })
    end,
    desc = "Live Grep Text (Include Ignored Files)",
  },
  { "<leader><space>", ":Telescope buffers<cr>", desc = "Find Buffer" },
  { "<leader>f", group = "Telescope Find" },
  {
    "<leader>fF",
    ":Telescope find_files hidden=true<CR>",
    desc = "Find File(Include Hidden Files)",
  },
  {
    "<leader>fN",
    ":Telescope find_files cwd=~/.config/nvim<CR>",
    desc = "Find Nvim Setting File",
  },
  { "<leader>fc", ":Telescope colorscheme<cr>", desc = "Find Color Scheme" },
  { "<leader>ff", ":Telescope find_files<cr>", desc = "Find File" },
  { "<leader>fh", ":Telescope help_tags<cr>", desc = "Find Help" },
  { "<leader>fk", ":Telescope keymaps<cr>", desc = "Find Keymap" },
  { "<leader>fo", ":Telescope oldfiles<cr>", desc = "Find Old File" },
  { "<leader>fr", ":Telescope registers<cr>", desc = "Find Register" },
  { "<leader>fv", ":Telescope vim_options<cr>", desc = "Find Vim Option" },
  { "<leader>g", group = "Telescope Git" },
  { "<leader>gl", ":Telescope git_status<cr>", desc = "Git Status" },
  { "<leader>gs", ":Telescope git_commits<cr>", desc = "Git Log" },
})
