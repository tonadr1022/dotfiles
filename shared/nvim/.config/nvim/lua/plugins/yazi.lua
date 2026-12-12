return {
  "mikavilpas/yazi.nvim",
  dependencies = { "folke/snacks.nvim" },
  cmd = "Yazi",
  keys = {
    { "<leader>-", "<cmd>Yazi<cr>", mode = { "n", "x" }, desc = "Yazi at current file" },
    { "<leader>cw", "<cmd>Yazi cwd<cr>", desc = "Yazi at working directory" },
    { "<C-Up>", "<cmd>Yazi toggle<cr>", desc = "Resume Yazi" },
  },
  opts = { keymaps = { show_help = "<F1>" } },
}
