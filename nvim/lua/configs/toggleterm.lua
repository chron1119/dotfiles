local toggleterm = require("toggleterm")
toggleterm.setup({
  on_open = function()
    vim.cmd("startinsert")
  end,
})

local wk = require("which-key")

local terminal_api = require("toggleterm.terminal")
local Terminal = terminal_api.Terminal

---@param direction string
local function toggle_term(direction)
  -- 同じ番号のターミナルがあれば、Terminal:new() は既存のものを返す
  local terminal = Terminal:new({ count = vim.v.count1, direction = direction })
  if terminal:is_open() and terminal.direction ~= direction then
    terminal:close()
  end
  terminal:toggle(nil, direction)
end

local function toggle_horizontal_term()
  toggle_term("horizontal")
end

local function toggle_float_term()
  toggle_term("float")
end

wk.add({
  noremap = true,
  silent = true,
  mode = { "n", "t" },
  { "<C-\\>", toggle_horizontal_term },
  { "<M-t>", toggle_horizontal_term },
  { "<M-d>", toggle_float_term },
})

local function set_terminal_keymap()
  wk.add({
    buffer = 0,
    mode = { "t" },
    { "<esc><esc>", [[<C-\><C-n>]], desc = "Change Normal Mode" },
    { "<M-h>", [[<cmd>wincmd h<cr>]], desc = "Move Left Window" },
    { "<M-j>", [[<cmd>wincmd j<cr>]], desc = "Move Down Window" },
    { "<M-k>", [[<cmd>wincmd k<cr>]], desc = "Move Up Window" },
    { "<M-l>", [[<cmd>wincmd l<cr>]], desc = "Move Right Window" },
  })
end
local group = vim.api.nvim_create_augroup("MyToggleTerm", {})
vim.api.nvim_create_autocmd({ "TermOpen" }, {
  group = group,
  pattern = "term://*#toggleterm#*",
  callback = set_terminal_keymap,
})

local function close_term_all()
  for _, term in ipairs(terminal_api.get_all()) do
    term:close()
  end
end

---@param win integer
---@return boolean
local function is_normal_file_win(win)
  local buf = vim.api.nvim_win_get_buf(win)
  return vim.api.nvim_win_get_config(win).relative == "" and vim.bo[buf].buftype == ""
end

-- 最後の通常ファイルのウィンドウを閉じるときだけ、ターミナルも閉じて終了を妨げないようにする
vim.api.nvim_create_autocmd({ "QuitPre" }, {
  group = group,
  callback = function()
    local cur = vim.api.nvim_get_current_win()
    if not is_normal_file_win(cur) then
      return
    end
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if win ~= cur and is_normal_file_win(win) then
        return
      end
    end
    close_term_all()
  end,
})
