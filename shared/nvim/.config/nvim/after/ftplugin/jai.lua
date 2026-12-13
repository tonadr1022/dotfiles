if require("config.features").jai then
  vim.opt_local.errorformat:prepend([[%f:%l\,%v: %t%\a\*:%m]])
end
