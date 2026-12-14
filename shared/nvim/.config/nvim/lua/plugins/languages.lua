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
        slangd = {
          filetypes = { "slang", "hlsl", "shaderslang" },
          on_init = function(client)
            if not client.root_dir then
              return
            end

            local path = vim.fs.joinpath(client.root_dir, "slangd-settings.json")
            if vim.fn.filereadable(path) == 0 then
              return
            end
            local ok, settings = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
            local slang = ok and type(settings) == "table" and settings.slang
            if type(slang) ~= "table" then
              vim.notify("Could not read slangd settings from " .. path, vim.log.levels.WARN)
              return
            end

            local platform = vim.tbl_get(settings, "platforms", vim.uv.os_uname().sysname) or {}
            client.settings = vim.tbl_deep_extend("force", client.settings, {
              slang = {
                additionalSearchPaths = vim.tbl_map(function(dir)
                  return vim.fs.joinpath(client.root_dir, dir)
                end, slang.additionalSearchPaths or {}),
                predefinedMacros = platform.predefinedMacros or slang.predefinedMacros,
              },
            })
            -- Ask slangd to pull Neovim's nested settings via workspace/configuration.
            client:notify("workspace/didChangeConfiguration", { settings = vim.NIL })
          end,
        },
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
    opts = { enable = false },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        cmake = { "cmake_format" },
        objc = { "clang_format" },
        objcpp = { "clang_format" },
        hlsl = { "clang_format" },
        slang = { lsp_format = "prefer" },
      },
    },
  },
}
