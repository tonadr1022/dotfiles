vim.g.lazyvim_picker = "snacks"
vim.g.lazyvim_explorer = "neo-tree"

local opt = vim.opt
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.colorcolumn = "120"
opt.cursorlineopt = "number"
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.scrolloff = 10
opt.spell = true
opt.spelllang = "en_us"
opt.spelloptions = "camel"
opt.showmode = true

opt.swapfile = false
opt.updatetime = 50
opt.timeoutlen = 150
opt.inccommand = "split"
opt.cmdheight = 0

vim.filetype.add({
  extension = {
    jai = "jai",
    hlsl = "hlsl",
    hlsli = "hlsl",
    slang = "slang",
  },
})
