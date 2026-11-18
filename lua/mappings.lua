-- Load NvChad's base maps first (including <leader>x to close the current buffer
-- and Tab / Shift-Tab to cycle through buffers), then apply local overrides.
require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set
local unmap = vim.keymap.del

-- General editing shortcuts. The leader key is Space; keymap descriptions are
-- also shown by WhichKey where available.
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>", { desc = "Exit insert mode" })

-- Duplicates of <leader>gc / <leader>gs; <leader>c is reserved for CMake / code.
pcall(unmap, "n", "<leader>cm")
pcall(unmap, "n", "<leader>gt")

-- CMake Tools actions and the code inlay-hint toggle use the <leader>c group.
map("n", "<leader>cg", "<cmd>CMakeGenerate<cr>", { desc = "CMake generate" })
map("n", "<leader>cb", "<cmd>CMakeBuild<cr>", { desc = "CMake build" })
map("n", "<leader>cr", "<cmd>CMakeRun<cr>", { desc = "CMake run" })
map("n", "<leader>ct", "<cmd>CMakeSelectBuildTarget<cr>", { desc = "CMake select target" })
map("n", "<leader>cl", "<cmd>CMakeSelectLaunchTarget<cr>", { desc = "CMake select launch target" })
map("n", "<leader>cp", "<cmd>CMakeSelectConfigurePreset<cr>", { desc = "CMake select preset" })
map("n", "<leader>cB", "<cmd>CMakeSelectBuildType<cr>", { desc = "CMake select build type" })
map("n", "<leader>cT", "<cmd>CMakeRunTest<cr>", { desc = "CMake run tests" })
map("n", "<leader>cs", "<cmd>CMakeStopRunner<cr>", { desc = "CMake stop runner" })
map("n", "<leader>cc", "<cmd>CMakeClean<cr>", { desc = "CMake clean" })

map("n", "<leader>ci", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = 0 }, { bufnr = 0 })
end, { desc = "Code toggle inlay hints" })

local cpp_globs = { "*.h", "*.hpp", "*.cpp", "*.cxx", "*.cmake", "CMakeLists.txt" }

local function repo_root()
  return vim.fs.root(0, ".git") or vim.fn.getcwd()
end

-- Telescope searches restricted to C/C++ and CMake source/config files.
map("n", "<leader>fc", function()
  local cmd = { "rg", "--files" }
  for _, glob in ipairs(cpp_globs) do
    vim.list_extend(cmd, { "--glob", glob })
  end
  require("telescope.builtin").find_files { cwd = repo_root(), find_command = cmd, prompt_title = "Find C++ Files" }
end, { desc = "telescope find C++ files" })

map("n", "<leader>fg", function()
  require("telescope.builtin").live_grep { cwd = repo_root(), glob_pattern = cpp_globs, prompt_title = "Grep C++ Files" }
end, { desc = "telescope grep C++ files" })

-- Git actions: LazyGit for the full UI, Telescope for branches/commits/status.
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "Git LazyGit" })
map("n", "<leader>gb", "<cmd>Telescope git_branches<cr>", { desc = "Git branches" })
map("n", "<leader>gc", "<cmd>Telescope git_commits<cr>", { desc = "Git commits" })
map("n", "<leader>gs", "<cmd>Telescope git_status<cr>", { desc = "Git status" })

-- Remove NvChad's built-in terminal shortcuts; this config uses Alt+arrows
-- for window layout instead.
pcall(unmap, "n", "<leader>h")
pcall(unmap, "n", "<leader>v")
pcall(unmap, { "n", "t" }, "<A-i>")
pcall(unmap, { "n", "t" }, "<A-h>")
pcall(unmap, { "n", "t" }, "<A-v>")
pcall(unmap, "t", "<C-x>")

-- Duplicate the current buffer in a vertical split on the requested side.
map("n", "<A-Left>", "<cmd>leftabove vsplit<cr>", { desc = "window split left" })
map("n", "<A-Right>", "<cmd>rightbelow vsplit<cr>", { desc = "window split right" })

-- nvim-dap / dap-ui controls for breakpoints, execution, stepping, and UI.
map("n", "<leader>db", function()
  require("dap").toggle_breakpoint()
end, { desc = "Debug breakpoint" })
map("n", "<leader>dB", function()
  require("dap").set_breakpoint(vim.fn.input "Breakpoint condition: ")
end, { desc = "Debug conditional breakpoint" })
map("n", "<leader>dc", function()
  require("dap").continue()
end, { desc = "Debug continue" })
map("n", "<leader>dC", function()
  require("dap").run_to_cursor()
end, { desc = "Debug run to cursor" })
map("n", "<leader>di", function()
  require("dap").step_into()
end, { desc = "Debug step into" })
map("n", "<leader>do", function()
  require("dap").step_over()
end, { desc = "Debug step over" })
map("n", "<leader>dO", function()
  require("dap").step_out()
end, { desc = "Debug step out" })
map("n", "<leader>dr", function()
  require("dap").restart()
end, { desc = "Debug restart" })
map("n", "<leader>dt", function()
  require("dap").terminate()
end, { desc = "Debug terminate" })
map("n", "<leader>du", function()
  require("dapui").toggle()
end, { desc = "Debug UI" })
