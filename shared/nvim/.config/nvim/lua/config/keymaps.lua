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
  local current = vim.api.nvim_get_current_buf()
  local priority = { [vim.fn.bufnr("#")] = 1 }
  priority[current] = 0
  Snacks.picker.buffers({
    current = true,
    hidden = true,
    nofile = true,
    transform = function(item)
      return item.buf == current or (item.info.listed == 1 and item.buftype ~= "nofile")
    end,
    matcher = { sort_empty = true },
    sort = function(a, b)
      local left, right = priority[a.buf] or 2, priority[b.buf] or 2
      if left == right then
        return a.idx < b.idx
      end
      return left < right
    end,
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
    confirm = function(picker, item)
      if item and item.buf == current then
        picker:close()
      else
        picker:action("jump")
      end
    end,
    on_show = function(picker)
      local count = picker.list:count()
      picker.list:move(backwards and count or math.min(2, count), true)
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
map("n", "<leader>xl", vim.diagnostic.setloclist, { desc = "Diagnostics to location list" })
map("n", "<leader>ob", function()
  require("config.tasks").build()
end, { desc = "Build Project" })
map("n", "<leader>or", "<cmd>ProjectRun<cr>", { desc = "Run Project Task" })
map("n", "<leader>oR", function()
  require("config.tasks").rerun()
end, { desc = "Rerun Project Task" })
map("n", "<leader>od", "<cmd>ProjectDebug<cr>", { desc = "Build and Debug Project" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>cf", function()
  vim.lsp.buf.code_action({ context = { only = { "quickfix" } }, apply = true })
end, { desc = "Quick fix" })
map("n", "<leader>cX", function()
  require("config.fix_all")()
end, { desc = "Fix All in Buffer" })

map("n", "<leader>ut", function()
  if vim.fn.exists(":Undotree") == 0 then
    vim.cmd.packadd("nvim.undotree")
  end
  vim.cmd.Undotree()
end, { desc = "Toggle undo history" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
