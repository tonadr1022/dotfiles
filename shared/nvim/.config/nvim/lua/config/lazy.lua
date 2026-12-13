local lazypath = vim.env.LAZY or vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local result = vim
    .system({
      "git",
      "clone",
      "--filter=blob:none",
      "--branch=stable",
      "https://github.com/folke/lazy.nvim.git",
      lazypath,
    }, { text = true })
    :wait()
  if result.code ~= 0 then
    error("Failed to install lazy.nvim:\n" .. result.stderr)
  end
end

vim.opt.rtp:prepend(lazypath)

local features = require("config.features")
local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
if not features.go then
  local machine_lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json"
  if not vim.uv.fs_stat(machine_lockfile) and vim.uv.fs_stat(lockfile) then
    vim.fn.mkdir(vim.fs.dirname(machine_lockfile), "p")
    vim.fn.writefile(vim.fn.readfile(lockfile), machine_lockfile)
  end
  lockfile = machine_lockfile
end

require("lazy").setup({
  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { import = "lazyvim.plugins.extras.lang.go", enabled = features.go },
    { import = "plugins" },
  },
  lockfile = lockfile,
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = true, notify = false },
})
