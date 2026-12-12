local map = vim.keymap.set

map("n", "<C-c>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlighting" })
map({ "i", "x" }, "<C-c>", "<esc>")
map("n", "<leader>;", ":")
map({ "n", "x" }, "<C-d>", "<C-d>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

map("n", "<leader>vv", "<cmd>vsplit<cr>", { desc = "Vertical split" })
map("n", "<leader>vh", "<cmd>split<cr>", { desc = "Horizontal split" })
map("n", "<leader>fw", "<cmd>wall | only<cr>", { desc = "Save all and close other windows" })
map("n", "<leader>rr", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Send diagnostics to location list" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>cf", function()
  vim.lsp.buf.code_action({ context = { only = { "quickfix" } }, apply = true })
end, { desc = "Quick fix" })
map("t", "<esc><esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
