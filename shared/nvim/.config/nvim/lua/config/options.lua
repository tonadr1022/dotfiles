local opt = vim.opt

opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.colorcolumn = "120"
opt.scrolloff = 10
opt.cursorlineopt = "number"
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

opt.spell = true
opt.spelllang = "en_us"
opt.spelloptions = "camel"

opt.swapfile = false
opt.inccommand = "split"
opt.updatetime = 50
opt.timeoutlen = 200
opt.pumheight = 8
opt.cmdheight = 0

opt.isfname:append("@-@")
vim.g.lazyvim_picker = "snacks"
vim.g.lazyvim_explorer = "neo-tree"
vim.g.ai_cmp = false

vim.filetype.add({
  extension = {
    hlsl = "hlsl",
    hlsli = "hlsl",
    jai = "jai",
    slang = "slang",
  },
})
