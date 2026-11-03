require "nvchad.autocmds"

-- Tools installed through Mason. Run :MasonInstallAll on a fresh machine.
-- ripgrep (Telescope live_grep) is not in Mason: winget install BurntSushi.ripgrep.MSVC
local mason_packages = { "codelldb", "neocmakelsp", "stylua", "taplo", "tree-sitter-cli" }

vim.api.nvim_create_user_command("MasonInstallAll", function()
  vim.cmd("MasonInstall " .. table.concat(mason_packages, " "))
end, { desc = "Install all Mason packages used by this config" })
