require("nvchad.configs.lspconfig").defaults()

vim.lsp.log.set_level(vim.log.levels.WARN)

vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=iwyu",
    "--log=error",
  },
  -- No CMakeLists.txt here: nested CMakeLists.txt files would make subdirectories the root.
  root_markers = {
    ".clangd",
    ".clang-tidy",
    ".clang-format",
    "compile_commands.json",
    "compile_flags.txt",
    ".git",
  },
})

local servers = {}

-- Only enable servers whose binaries are available. qmlls ships with Qt 6 (Qt's bin directory must be on PATH);
-- neocmakelsp and taplo are installed through Mason.
for name, bin in pairs {
  clangd = "clangd",
  qmlls = "qmlls",
  neocmake = "neocmakelsp",
  taplo = "taplo",
} do
  if vim.fn.executable(bin) == 1 then
    table.insert(servers, name)
  end
end

vim.lsp.enable(servers)

-- read :h vim.lsp.config for changing options of lsp servers
