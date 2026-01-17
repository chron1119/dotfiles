local copilot = {
  name = "copilot",
  model = "gpt-5-mini",
}

require("codecompanion").setup({
  strategies = {
    chat = copilot,
    inline = copilot,
    cmd = copilot,
  },
})
