return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
  opts = {},
  keys = {
    {
      "<leader>gd",
      function()
        Snacks.picker.git_branches({
          all = true,
          title = "Diff vs base",
          confirm = function(picker, item)
            picker:close()
            if item and item.branch then
              local base = item.branch:gsub("^remotes/", "")
              vim.schedule(function()
                vim.cmd.DiffviewOpen({ args = { base .. "...HEAD", "--imply-local" } })
              end)
            end
          end,
        })
      end,
      desc = "Diff vs base (editable)",
    },
    { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Close Diffview" },
  },
}
