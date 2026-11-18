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

local function find_header(bufnr, name)
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
  local root = vim.fs.root(bufnr, ".git") or vim.fn.getcwd()
  local path = vim.fn.findfile(name, dir .. ";" .. root)
  if path == "" then
    path = vim.fn.findfile(name, root .. "/**")
  end
  if path == "" then
    vim.notify("Header not found: " .. name, vim.log.levels.WARN)
    return
  end
  vim.cmd.edit(vim.fn.fnameescape(path))
end

-- On an #include line, open the included header; otherwise go to the type definition.
local function goto_header_or_type(client, bufnr)
  local line = vim.api.nvim_get_current_line()
  local start, name = line:match '^%s*#%s*include%s*[<"]()([^>"]+)[>"]'
  if not name then
    vim.lsp.buf.type_definition()
    return
  end

  local params = {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    position = { line = vim.api.nvim_win_get_cursor(0)[1] - 1, character = start - 1 },
  }
  client:request("textDocument/definition", params, function(err, result)
    if not err and result and not vim.tbl_isempty(result) then
      local location = vim.islist(result) and result[1] or result
      vim.lsp.util.show_document(location, client.offset_encoding, { focus = true })
    else
      find_header(bufnr, name)
    end
  end, bufnr)
end

-- Registered after NvChad's LspAttach handler so these buffer-local maps override its <leader>D.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client or client.name ~= "clangd" then
      return
    end
    local bufnr = args.buf
    vim.keymap.set("n", "<leader>D", function()
      goto_header_or_type(client, bufnr)
    end, { buffer = bufnr, desc = "LSP go to header / type definition" })
    vim.keymap.set(
      "n",
      "<leader>ch",
      "<cmd>LspClangdSwitchSourceHeader<cr>",
      { buffer = bufnr, desc = "Code switch source/header" }
    )
  end,
})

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
