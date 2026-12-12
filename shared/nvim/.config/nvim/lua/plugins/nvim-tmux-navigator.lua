return {
  "christoomey/vim-tmux-navigator",
  keys = {
    { "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", desc = "Previous pane" },
    { "<C-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Left pane" },
    { "<C-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Lower pane" },
    { "<C-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Upper pane" },
    { "<C-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Right pane" },
  },
}
