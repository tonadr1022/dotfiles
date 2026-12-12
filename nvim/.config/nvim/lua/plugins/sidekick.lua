return {
  "folke/sidekick.nvim",
  lazy = false,
  keys = function(_, keys)
    -- -- Harpoon uses <leader>a.
    -- return vim.tbl_map(function(key)
    --   local mapping = vim.deepcopy(key)
    --   mapping[1] = mapping[1]:gsub("^<leader>a", "<leader>z")
    --   return mapping
    -- end, keys)
  end,
}
