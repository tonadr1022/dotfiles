local path = vim.fn.stdpath("config") .. "/local.json"
local local_config = {}
if vim.uv.fs_stat(path) then
  local_config = vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
  vim.validate("local.json", local_config, "table")
  vim.validate("local.json: go", local_config.go, "boolean", true)
  vim.validate("local.json: jai", local_config.jai, "boolean", true)
end

return {
  go = local_config.go ~= false,
  jai = local_config.jai ~= false,
}
