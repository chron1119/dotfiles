local M = {}

-- Retrieve the current directory for the winbar
function M.winbar()
  local dir = require("oil").get_current_dir()
  if dir then
    return vim.fn.fnamemodify(dir, ":~")
  else
    -- If there is no current directory (e.g. over ssh), just show the buffer name
    return vim.api.nvim_buf_get_name(0)
  end
end

local detail = false
require("oil").setup({
  keymaps = {
    ["gd"] = {
      desc = "Toggle file detail view",
      callback = function()
        detail = not detail
        if detail then
          require("oil").set_columns({ "icon", "permissions", "size", "mtime" })
        else
          require("oil").set_columns({ "icon" })
        end
      end,
    },
  },
  win_options = {
    winbar = "%!v:lua.require'configs.oil'.winbar()",
  },
})

local wk = require("which-key")

wk.add({
  { "-", "<cmd>Oil<cr>", desc = "Open parent directry" },
})

return M
