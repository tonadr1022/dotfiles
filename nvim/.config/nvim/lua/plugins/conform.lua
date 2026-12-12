return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        objc = { "clang_format" },
        objcpp = { "clang_format" },
        hlsl = { "clang_format" },
        slang = { lsp_format = "prefer" },
      },
    },
  },
}
