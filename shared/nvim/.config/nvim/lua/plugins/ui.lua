return {
  { "akinsho/bufferline.nvim", enabled = false },
  { "folke/flash.nvim", enabled = false },
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
      styles = { sidebars = "transparent", floats = "transparent" },
      hide_inactive_statusline = true,
    },
  },
  {
    "folke/snacks.nvim",
    opts = {
      terminal = { win = { position = "float" } },
      lazygit = { win = { width = 0, height = 0 } },
      scroll = { enabled = false },
      indent = { enabled = false },
    },
  },
  {
    "folke/noice.nvim",
    opts = {
      cmdline = { view = "cmdline" },
      messages = { enabled = false },
      lsp = { message = { enabled = false } },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = { enable_diagnostics = false },
  },
}
