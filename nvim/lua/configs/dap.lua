local map = vim.keymap.set

-- dap settings
require("mason-nvim-dap").setup({
  ensure_installed = { "python", "js" },
  automatic_installation = false,
  handlers = {
    -- python も含め、Mason で導入したアダプターを使う既定の設定にする
    function(config)
      require("mason-nvim-dap").default_setup(config)
    end,
  },
})

-- dap keymaps
local dap_opts = function(desc)
  return { desc = "nvim-dap : " .. desc, silent = true }
end
local dap = require("dap")
map("n", "<F5>", dap.continue, dap_opts("Continue"))
map("n", "<F10>", dap.step_over, dap_opts("StepOver"))
map("n", "<F11>", dap.step_into, dap_opts("StepIn"))
map("n", "<F12>", dap.step_out, dap_opts("StepOut"))
map("n", "<leader>b", dap.toggle_breakpoint, dap_opts("Toggle Breakpoint"))
map("n", "<leader>B", function()
  dap.set_breakpoint(vim.fn.input("Breakpoint condition: "), nil, nil)
end, dap_opts("Set Condition Breakpoint"))
map("n", "<leader>lp", function()
  dap.set_breakpoint(nil, nil, vim.fn.input("Log message: "))
end, dap_opts("Set breakpoint and log message"))
map("n", "<leader>dr", dap.repl.open, dap_opts("Open a REPL / Debug-console"))
map("n", "<leader>dl", dap.run_last, dap_opts("Re-runs the last debug adapter"))

-- dapui setup
local dapui = require("dapui")
local dapui_config = require("dapui.config")
dapui_config.layouts = {
  {
    elements = {
      { id = "watches", size = 0.20 },
      { id = "stacks", size = 0.20 },
      { id = "breakpoints", size = 0.20 },
      { id = "scopes", size = 0.40 },
    },
    size = 64,
    position = "right",
  },
  {
    elements = {
      "repl",
      "console",
    },
    size = 0.20,
    position = "bottom",
  },
}
dapui.setup(dapui_config)

-- dapui keymap
local dapui_opts = function(desc)
  return { desc = "dap-ui: " .. desc }
end
map("n", "<space>d", function()
  dapui.toggle()
end, dapui_opts("Toggle"))
