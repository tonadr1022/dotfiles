vim.g.lazyvim_picker = "snacks"
vim.g.lazyvim_explorer = "neo-tree"

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.colorcolumn = "120"
vim.opt.cursorlineopt = "number"
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.scrolloff = 10
vim.opt.spell = true
vim.opt.spelllang = "en_us"
vim.opt.spelloptions = "camel"
vim.opt.spellcapcheck = ""
vim.opt.showmode = true

vim.opt.swapfile = false
vim.opt.updatetime = 50
vim.opt.timeoutlen = 150
vim.opt.inccommand = "split"
vim.opt.cmdheight = 0

vim.o.exrc = true

vim.filetype.add({
  extension = {
    jai = "jai",
    hlsl = "hlsl",
    hlsli = "hlsl",
    slang = "slang",
  },
})
