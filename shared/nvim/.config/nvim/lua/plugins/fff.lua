local function project_picker(method, opts)
  return function()
    require("fff")[method](vim.tbl_extend("force", { cwd = LazyVim.root() }, opts or {}))
  end
end

return {
  "dmtrKovalenko/fff.nvim",
  build = function()
    require("fff.download").download_or_build_binary()
  end,
  opts = {
    layout = {
      height = 1.0,
      width = 1.0,
      preview_size = 0.65,
    },
  },
  keys = {
    { "<leader><space>", project_picker("find_files"), desc = "Find Files (Root Dir)" },
    { "<leader>ff", project_picker("find_files"), desc = "Find Files (Root Dir)" },
    { "<leader>sf", project_picker("find_files"), desc = "Find Files (Root Dir)" },
    { "<leader>/", project_picker("live_grep"), desc = "Grep (Root Dir)" },
    { "<leader>sg", project_picker("live_grep"), desc = "Grep (Root Dir)" },
    {
      "<leader>sz",
      project_picker("live_grep", { grep = { modes = { "fuzzy", "plain" } } }),
      desc = "Fuzzy Grep (Root Dir)",
    },
    {
      "<leader>sw",
      project_picker("live_grep_under_cursor"),
      mode = { "n", "x" },
      desc = "Grep Word or Selection (Root Dir)",
    },
    {
      "<leader>fF",
      function()
        require("fff").find_files()
      end,
      desc = "Find Files (cwd)",
    },
    {
      "<leader>sG",
      function()
        require("fff").live_grep()
      end,
      desc = "Grep (cwd)",
    },
    {
      "<leader>sW",
      function()
        require("fff").live_grep_under_cursor()
      end,
      mode = { "n", "x" },
      desc = "Grep Word or Selection (cwd)",
    },
  },
}
