return {
  { "akinsho/bufferline.nvim", enabled = false },
  { "folke/flash.nvim", enabled = false },
  { "folke/noice.nvim", enabled = false },
  { "nvim-neo-tree/neo-tree.nvim", opts = { enable_diagnostics = false } },
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
      styles = { sidebars = "transparent", floats = "transparent" },
      hide_inactive_statusline = true,
      on_colors = function(colors)
        colors.error = "#ff0000"
      end,
      on_highlights = function(highlights)
        highlights.LspInlineCompletion = { fg = "#808080", italic = true }
      end,
    },
  },
  {
    "folke/trouble.nvim",
    keys = {
      { "<leader>ol", "<cmd>Trouble symbols toggle focus=true<cr>", desc = "Symbols outline" },
    },
  },
}
