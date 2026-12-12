return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
  keys = {
    {
      "<leader>gd",
      function()
        Snacks.picker.git_branches({
          all = true,
          title = "Diff against branch",
          confirm = function(picker, item)
            picker:close()
            if item and item.branch then
              local base = item.branch:gsub("^remotes/", "")
              vim.cmd.DiffviewOpen({ args = { base .. "...HEAD", "--imply-local" } })
            end
          end,
        })
      end,
      desc = "Diff working tree against branch",
    },
    { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Close Diffview" },
  },
}
