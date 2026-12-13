local features = require("config.features")
local parsers = { "glsl", "hlsl", "objc" }
if features.jai then
  parsers[#parsers + 1] = "jai"
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = false },
      servers = {
        glsl_analyzer = {},
        gopls = { enabled = features.go },
        jails = { mason = false, enabled = features.jai and vim.fn.executable("jails") == 1 },
        neocmake = { mason = false },
        slangd = { filetypes = { "slang", "hlsl", "shaderslang" } },
      },
    },
  },
  { "Civitasv/cmake-tools.nvim", enabled = false },
  {
    "nvim-treesitter/nvim-treesitter",
    init = function()
      if not features.jai then
        return
      end
      vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("jai_parser", { clear = true }),
        pattern = "TSUpdate",
        callback = function()
          require("nvim-treesitter.parsers").jai = {
            install_info = {
              url = "https://github.com/constantitus/tree-sitter-jai",
              branch = "master",
              queries = "queries",
            },
          }
        end,
      })
    end,
    opts = { ensure_installed = parsers },
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "LazyFile",
    opts = {},
  },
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
