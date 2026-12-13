local map = vim.keymap.set

map("n", "<C-c>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlighting" })
map({ "i", "x" }, "<C-c>", "<Esc>")
map("n", "<leader>;", ":")
map({ "n", "x" }, "<C-d>", "<C-d>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

local control_is_down
if vim.fn.has("mac") == 1 and not vim.env.SSH_CONNECTION then
  local ok, core_graphics = pcall(function()
    local ffi = require("ffi")
    ffi.cdef("uint64_t CGEventSourceFlagsState(int32_t state_id);")
    return ffi.load("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics")
  end)
  if ok then
    control_is_down = function()
      local combined_session_state = 0
      local control_mask = 0x40000
      local flags = core_graphics.CGEventSourceFlagsState(combined_session_state)
      return bit.band(tonumber(flags), control_mask) ~= 0
    end
  end
end

local function confirm_on_control_release(picker)
  vim.defer_fn(function()
    if picker.closed then
      return
    end
    if control_is_down() then
      confirm_on_control_release(picker)
    elseif picker:current({ resolve = false }) then
      picker:action("confirm")
    else
      picker:close()
    end
  end, 16)
end

local function switch_buffer(backwards)
  Snacks.picker.buffers({
    current = false,
    focus = "list",
    layout = {
      preset = "select",
      fullscreen = false,
      preview = "main",
      hidden = { "input" },
      cycle = true,
      layout = { width = 0.4, min_width = 30, max_width = 64, height = 0.32 },
    },
    win = {
      list = {
        keys = {
          ["<C-Tab>"] = "list_down",
          ["<C-S-Tab>"] = "list_up",
          ["<Esc>"] = "cancel",
        },
      },
    },
    on_show = function(picker)
      if backwards then
        picker.list:move(-1)
      end
      if control_is_down then
        confirm_on_control_release(picker)
      end
    end,
  })
end

map("n", "<C-Tab>", function()
  switch_buffer(false)
end, { desc = "Next recent buffer" })
map("n", "<C-S-Tab>", function()
  switch_buffer(true)
end, { desc = "Previous recent buffer" })
map("i", "<C-Tab>", "<Esc><C-Tab>", { remap = true, desc = "Next recent buffer" })
map("i", "<C-S-Tab>", "<Esc><C-S-Tab>", { remap = true, desc = "Previous recent buffer" })

map("n", "<leader>vv", "<cmd>vsplit<cr>", { desc = "Vertical split" })
map("n", "<leader>vh", "<cmd>split<cr>", { desc = "Horizontal split" })
map("n", "<leader>fw", "<cmd>wall | only<cr>", { desc = "Save all and close other windows" })
map("n", "<leader>rr", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics to location list" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>cf", function()
  vim.lsp.buf.code_action({ context = { only = { "quickfix" } }, apply = true })
end, { desc = "Quick fix" })

map("n", "<leader>ut", function()
  if vim.fn.exists(":Undotree") == 0 then
    vim.cmd.packadd("nvim.undotree")
  end
  vim.cmd.Undotree()
end, { desc = "Toggle undo history" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
