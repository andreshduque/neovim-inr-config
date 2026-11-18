return {
  -- Format buffers before saving; formatter selection lives in configs/conform.lua.
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    opts = require "configs.conform",
  },

  -- Rust language-server integration. Rust-only <leader>r mappings are defined
  -- with this spec so they load only for Rust buffers.
  {
    "mrcjkb/rustaceanvim",
    version = "^6",
    ft = { "rust" },

    init = function()
      vim.g.rustaceanvim = {
        server = {
          default_settings = {
            ["rust-analyzer"] = {
              cargo = {
                allFeatures = true,
              },
              check = {
                command = "clippy",
              },
            },
          },
        },
      }
    end,

    keys = {
      {
        "<leader>rr",
        "<cmd>RustLsp runnables<CR>",
        desc = "Rust runnables",
        ft = "rust",
      },
      {
        "<leader>re",
        "<cmd>RustLsp explainError<CR>",
        desc = "Rust explain error",
        ft = "rust",
      },
      {
        "<leader>rm",
        "<cmd>RustLsp expandMacro<CR>",
        desc = "Rust expand macro",
        ft = "rust",
      },
      {
        "<leader>rc",
        "<cmd>RustLsp openCargo<CR>",
        desc = "Rust open Cargo.toml",
        ft = "rust",
      },
      {
        "<leader>rd",
        "<cmd>RustLsp debuggables<CR>",
        desc = "Rust debuggables",
        ft = "rust",
      },
      {
        "<leader>rt",
        "<cmd>RustLsp testables<CR>",
        desc = "Rust testables",
        ft = "rust",
      },
      {
        "<leader>ra",
        "<cmd>RustLsp codeAction<CR>",
        desc = "Rust code action",
        ft = "rust",
      },
      {
        "<leader>rh",
        "<cmd>RustLsp hover actions<CR>",
        desc = "Rust hover actions",
        ft = "rust",
      },
      {
        "<leader>rD",
        "<cmd>RustLsp renderDiagnostic<CR>",
        desc = "Rust render diagnostic",
        ft = "rust",
      },
    },
  },

  -- Cargo.toml helper for dependency versions/features, upgrades, and docs.
  -- Its buffer-local <leader>C mappings are installed only in Cargo.toml files.
  {
    "saecki/crates.nvim",
    tag = "stable",
    event = { "BufRead Cargo.toml" },
    opts = {
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },

    init = function()
      vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
        pattern = "Cargo.toml",
        callback = function(args)
          local function map(lhs, fn, desc)
            vim.keymap.set("n", lhs, function()
              require("crates")[fn]()
            end, { buffer = args.buf, desc = desc })
          end
          map("<leader>Cv", "show_versions_popup", "Crates show versions")
          map("<leader>Cf", "show_features_popup", "Crates show features")
          map("<leader>Cu", "upgrade_crate", "Crates upgrade crate")
          map("<leader>CA", "upgrade_all_crates", "Crates upgrade all")
          map("<leader>Cd", "open_documentation", "Crates open docs.rs")
        end,
      })
    end,
  },

  -- NvChad's LSP defaults plus project-specific server and buffer mappings.
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- Syntax parsing/highlighting and related language features; parsers are
  -- installed from the list below.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "bash",
        "c",
        "cmake",
        "cpp",
        "json",
        "lua",
        "luadoc",
        "markdown",
        "markdown_inline",
        "printf",
        "python",
        "qmldir",
        "qmljs",
        "rust",
        "toml",
        "vim",
        "vimdoc",
        "yaml",
      },
    },
  },

  -- Displays descriptions and grouped prefixes for leader-key mappings.
  {
    "folke/which-key.nvim",
    lazy = false,
    opts = {
      delay = 250,
      preset = "modern",
      spec = {
        { "<leader>c", group = "CMake / code" },
        { "<leader>C", group = "Crates" },
        { "<leader>d", group = "Debug / diagnostics" },
        { "<leader>f", group = "Find / format" },
        { "<leader>g", group = "Git" },
        { "<leader>r", group = "Rust / relative number" },
        { "<leader>t", group = "Themes" },
      },
    },
  },

  -- LazyGit is loaded when one of its commands is invoked; <leader>gg is in
  -- lua/mappings.lua. plenary.nvim is a required dependency.
  {
    "kdheepak/lazygit.nvim",
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
      "LazyGitFilterCurrentFile",
    },
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- File/buffer search and live grep; C/C++-specific mappings are in
  -- lua/mappings.lua. The native fzf extension improves Telescope sorting.
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release && cmake --install build --prefix build",
      },
    },
    opts = function(_, opts)
      opts.extensions = opts.extensions or {}
      opts.extensions.fzf = {
        fuzzy = true,
        override_generic_sorter = true,
        override_file_sorter = true,
        case_mode = "smart_case",
      }
      opts.extensions_list = opts.extensions_list or {}
      table.insert(opts.extensions_list, "fzf")
      return opts
    end,
  },

  -- CMake project configure/build/run/test commands; loaded for C, C++, and
  -- CMake buffers. Keybindings are grouped under <leader>c in lua/mappings.lua.
  {
    "Civitasv/cmake-tools.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    -- Load on C/C++/CMake buffers so cmake_regenerate_on_save is active from the start.
    ft = { "c", "cpp", "cmake" },
    cmd = {
      "CMakeBuild",
      "CMakeClean",
      "CMakeDebug",
      "CMakeGenerate",
      "CMakeRun",
      "CMakeRunTest",
      "CMakeSelectBuildPreset",
      "CMakeSelectBuildTarget",
      "CMakeSelectBuildType",
      "CMakeSelectConfigurePreset",
      "CMakeSelectLaunchTarget",
      "CMakeStopRunner",
    },
    opts = require "configs.cmake",
  },

  -- Debug Adapter Protocol support, UI, and virtual text; controls are mapped
  -- under <leader>d in lua/mappings.lua.
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "rcarriga/nvim-dap-ui",
      { "theHamsta/nvim-dap-virtual-text", opts = {} },
    },
    config = function()
      require "configs.dap"
    end,
  },

  -- Project file explorer; customize its width here. NvChad provides the
  -- standard <C-n> toggle and <leader>e focus mappings.
  {
    "nvim-tree/nvim-tree.lua",
    opts = {
      view = {
        width = 50,
      },
    },
  },
}
