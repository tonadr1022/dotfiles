local M = {}

local function project_root()
  local root = vim.fs.root(0, { { "build.jai", "CMakePresets.json" } })
  if root then
    return root
  end
  local repo = vim.fs.root(0, ".git")
  if repo and vim.uv.fs_stat(repo .. "/CMakeLists.txt") then
    return repo
  end
  return vim.fs.root(0, "CMakeLists.txt")
end

local function project_tasks(root)
  if not root then
    return {}
  end
  return require("overseer").list_tasks({
    filter = function(task)
      return task.cwd == root and task.metadata.project_task
    end,
    sort = function(a, b)
      return a.id > b.id
    end,
  })
end

local function collect_diagnostics(task)
  local diagnostics = {}
  local quickfix_id
  local errorformat = [[%DTask directory: %f,%f:%l\,%v: %t%\a\*:%m,]] .. vim.go.errorformat
  task:subscribe("on_output_lines", function(_, lines)
    local output = vim.list_extend({ "Task directory: " .. task.cwd }, lines)
    for _, item in ipairs(vim.fn.getqflist({ lines = output, efm = errorformat }).items) do
      if item.valid == 1 then
        diagnostics[#diagnostics + 1] = item
      end
    end
  end)
  task:subscribe("on_reset", function()
    diagnostics = {}
  end)
  task:subscribe("on_complete", function(_, status)
    if #diagnostics > 0 then
      vim.fn.setqflist({}, " ", { title = task.name, items = diagnostics })
      quickfix_id = vim.fn.getqflist({ id = 0 }).id
      if status == "FAILURE" then
        local win = vim.api.nvim_get_current_win()
        vim.cmd("botright copen")
        vim.api.nvim_set_current_win(win)
      end
    elseif quickfix_id and status == "SUCCESS" then
      vim.fn.setqflist({}, "r", { id = quickfix_id, items = {} })
      if vim.fn.getqflist({ id = 0 }).id == quickfix_id then
        vim.cmd("cclose")
      end
    end
  end)
end

local function start_task(root, name, cmd, on_success)
  local overseer = require("overseer")
  for _, task in ipairs(project_tasks(root)) do
    if task.name == name and task:is_running() then
      overseer.open({ direction = "bottom", enter = false, focus_task_id = task.id })
      vim.notify(name .. " is already running")
      return
    end
  end

  local task = overseer.new_task({
    name = name,
    cmd = cmd,
    cwd = root,
    metadata = { project_task = true },
    components = {
      "on_exit_set_status",
      "on_complete_notify",
      { "open_output", direction = "dock", on_start = "always" },
    },
  })
  collect_diagnostics(task)
  if on_success then
    task:subscribe("on_complete", function(_, status)
      if status == "SUCCESS" then
        vim.schedule(on_success)
      end
      return true
    end)
  end
  task:start()
end

local cmake_build = [=[
set -e
if [ ! -f build/Debug/CMakeCache.txt ]; then
  if cmake --list-presets=configure 2>/dev/null | grep -q '^[[:space:]]*"Debug"'; then
    cmake --preset Debug -B build/Debug
  else
    cmake -S . -B build/Debug -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
  fi
fi
exec cmake --build build/Debug --config Debug
]=]

function M.build()
  local root = project_root()
  if root and vim.uv.fs_stat(root .. "/CMakeLists.txt") then
    start_task(root, "CMake build (Debug)", { "sh", "-c", cmake_build })
  elseif root and vim.uv.fs_stat(root .. "/build.jai") and require("config.features").jai then
    start_task(root, "Jai build", { "jai", "build.jai" })
  else
    vim.notify("No enabled CMake or Jai build found", vim.log.levels.WARN)
  end
end

function M.run(name)
  local overseer = require("overseer")
  overseer.run_task({ name = name, autostart = false }, function(task, err)
    if err then
      vim.notify(err, vim.log.levels.WARN)
    elseif task then
      local tab
      task:set_component({ "open_output", direction = "dock", on_start = "always" })
      task:subscribe("on_start", function()
        tab = vim.api.nvim_get_current_tabpage()
        if task:get_component("on_result_diagnostics") then
          -- Overseer shares a namespace by task name but tracks buffers per task instance.
          vim.diagnostic.reset(vim.api.nvim_create_namespace(task.name))
        end
      end)
      task:subscribe("on_complete", function(_, status)
        if status == "SUCCESS" and tab and vim.api.nvim_tabpage_is_valid(tab) then
          vim.api.nvim_win_call(vim.api.nvim_tabpage_get_win(tab), overseer.close)
        end
      end)
      task:start()
    end
  end)
end

function M.rerun()
  local root = vim.fs.root(0, ".git") or project_root() or vim.fn.getcwd()
  local task = require("overseer").list_tasks({
    filter = function(candidate)
      return candidate.time_start ~= nil and vim.fs.relpath(root, candidate.cwd) ~= nil
    end,
    sort = function(a, b)
      local a_start = a.time_start or 0
      local b_start = b.time_start or 0
      if a_start == b_start then
        return a.id > b.id
      end
      return a_start > b_start
    end,
  })[1]
  if task then
    task:restart(true)
  else
    vim.notify("No previous task for this project", vim.log.levels.WARN)
  end
end

function M.debug(args)
  local root = project_root()
  if not root or not vim.uv.fs_stat(root .. "/CMakeLists.txt") then
    vim.notify("No CMake project found", vim.log.levels.WARN)
    return
  end

  local dap = require("dap")
  if dap.session() then
    dap.continue()
    return
  end

  for _, profile in ipairs(require("dap.ext.vscode").getconfigs(root .. "/.vscode/launch.json")) do
    if
      profile.name == "Debug (CMake)"
      and (profile.type == "lldb" or profile.type == "codelldb")
      and type(profile.program) == "string"
    then
      local function expand_workspace(value)
        if type(value) ~= "string" then
          return value
        end
        return (value:gsub("${workspaceFolder}", function()
          return root
        end))
      end
      local config = {
        name = profile.name,
        type = "codelldb",
        request = "launch",
        program = expand_workspace(profile.program),
        cwd = expand_workspace(profile.cwd or "${workspaceFolder}"),
        args = args and #args > 0 and args or profile.args,
        env = profile.env and vim.tbl_map(expand_workspace, profile.env),
        stopOnEntry = profile.stopOnEntry or profile.stopAtEntry,
        terminal = "integrated",
        preLaunchTask = profile.preLaunchTask,
      }
      if config.preLaunchTask then
        dap.run(config)
        return
      end
      start_task(root, "CMake build (Debug)", { "sh", "-c", cmake_build }, function()
        if not dap.session() then
          dap.run(config)
        end
      end)
      return
    end
  end
  vim.notify("No Debug (CMake) profile found in .vscode/launch.json. Use the normal DAP launcher.", vim.log.levels.WARN)
end

return M
