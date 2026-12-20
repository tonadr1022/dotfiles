vim.lsp.inline_completion.enable(true)

vim.api.nvim_create_user_command("ProjectRun", function(opts)
  require("config.tasks").run(opts.args ~= "" and opts.args or nil)
end, { nargs = "*", desc = "Select or run a named project task" })
vim.api.nvim_create_user_command("ProjectDebug", function(opts)
  require("config.tasks").debug(opts.fargs)
end, { nargs = "*", desc = "Build and debug the project" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "markdown.mdx" },
  callback = function(args)
    vim.diagnostic.enable(false, { bufnr = args.buf })
  end,
})
