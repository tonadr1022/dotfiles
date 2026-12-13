return {
  {
    "folke/sidekick.nvim",
    lazy = false,
    keys = {
      {
        "<leader>ac",
        function()
          require("sidekick.cli").toggle({ name = "codex", focus = true })
        end,
        desc = "Sidekick Toggle Codex",
      },
    },
    opts = {
      nes = {
        debounce = 50,
        trigger = {
          -- Neovim's native inline completion requests suggestions in insert mode.
          events = {
            "ModeChanged i:n",
            "TextChanged",
            "CursorMoved",
            "User SidekickNesDone",
          },
        },
        clear = {
          -- Only clear on Escape (or when invalid), instead of wiping on every insert keystroke
          events = {},
          esc = true,
        },
      },
    },
  },
}
