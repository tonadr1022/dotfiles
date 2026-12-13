return {
  "saghen/blink.cmp",
  opts = {
    completion = {
      list = { selection = { preselect = true, auto_insert = false } },
      ghost_text = { enabled = false },
    },
    keymap = {
      ["<Tab>"] = {
        "snippet_forward",
        function()
          return require("sidekick").nes_jump_or_apply()
        end,
        function()
          return vim.lsp.inline_completion.get()
        end,
        "fallback",
      },
    },
  },
}
