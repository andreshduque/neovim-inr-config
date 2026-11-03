require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set
local unmap = vim.keymap.del

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- Duplicates of <leader>gc / <leader>gs; <leader>c is reserved for CMake / code.
pcall(unmap, "n", "<leader>cm")
pcall(unmap, "n", "<leader>gt")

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

map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "Git LazyGit" })
map("n", "<leader>gb", "<cmd>Telescope git_branches<cr>", { desc = "Git branches" })
map("n", "<leader>gc", "<cmd>Telescope git_commits<cr>", { desc = "Git commits" })
map("n", "<leader>gs", "<cmd>Telescope git_status<cr>", { desc = "Git status" })

-- Terminals share ids with NvChad's <A-i>/<A-h>/<A-v>, which also work from inside the terminal.
-- Leader mappings stay normal-mode only so typing a space in a terminal is never delayed.
map("n", "<leader>tf", function()
  require("nvchad.term").toggle { pos = "float", id = "floatTerm" }
end, { desc = "Terminal floating (<A-i>)" })
map("n", "<leader>ts", function()
  require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" }
end, { desc = "Terminal horizontal split (<A-h>)" })
map("n", "<leader>tv", function()
  require("nvchad.term").toggle { pos = "vsp", id = "vtoggleTerm" }
end, { desc = "Terminal vertical (<A-v>)" })

local function toggle_claude()
  require("nvchad.term").toggle {
    pos = "float",
    id = "claudeTerm",
    cmd = "claude",
    float_opts = {
      width = 0.9,
      height = 0.9,
      row = 0.05,
      col = 0.05,
    },
  }
end
map("n", "<leader>aa", toggle_claude, { desc = "AI Claude terminal (<A-a>)" })
map({ "n", "t" }, "<A-a>", toggle_claude, { desc = "AI Claude terminal" })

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
