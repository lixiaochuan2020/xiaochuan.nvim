-- Language tooling. The heavy lifting is done by LazyVim "extras" listed in
-- lazyvim.json (python, markdown, json, yaml, toml, git). This file adapts them to
-- machines we cannot control, typically an HPC login node: no root, no Node.js,
-- no browser, possibly no internet on compute nodes.

-- Tools that need Node.js. When node is missing we disable them instead of
-- letting Mason fail noisily at every start.
local have_node = vim.fn.executable("node") == 1 and vim.fn.executable("npm") == 1
local npm_tools = { "markdownlint-cli2", "markdown-toc", "prettier" }

return {
  -- LSP servers -------------------------------------------------------------
  {
    "neovim/nvim-lspconfig",
    opts = {
      -- Show diagnostics inline but keep them unobtrusive.
      diagnostics = { virtual_text = { spacing = 4, prefix = "●" } },
      -- Inlay hints are useful but noisy; toggle with <leader>uh.
      inlay_hints = { enabled = false },
      servers = {
        basedpyright = {
          settings = {
            basedpyright = {
              -- "recommended" (basedpyright default) is very strict; "standard" matches pyright.
              analysis = {
                typeCheckingMode = "standard",
                autoImportCompletions = true,
                diagnosticMode = "openFilesOnly",
              },
            },
          },
        },
        ruff = {
          init_options = {
            settings = {
              -- Prefer settings from the project's pyproject.toml / ruff.toml.
              lineLength = 88,
            },
          },
        },
        -- vscode-json-language-server and yaml-language-server are npm packages.
        jsonls = { enabled = have_node },
        yamlls = { enabled = have_node },
      },
    },
  },

  -- Formatters ----------------------------------------------------------------
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      -- ruff replaces black + isort; the binary comes with the ruff LSP install.
      opts.formatters_by_ft.python = { "ruff_organize_imports", "ruff_format" }
      -- Without Node there is no prettier for Markdown; leave those buffers alone.
      if not have_node then
        opts.formatters_by_ft.markdown = {}
        opts.formatters_by_ft["markdown.mdx"] = {}
      end
    end,
  },

  -- Linters -------------------------------------------------------------------
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      if not have_node then
        opts.linters_by_ft = opts.linters_by_ft or {}
        opts.linters_by_ft.markdown = {}
      end
    end,
  },

  -- Mason (installs LSP servers / formatters into ~/.local/share/nvim/mason) -----
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Pin the package registry release. Every machine then installs the very same
      -- tool versions (basedpyright, ruff, lua-language-server, ...). To pick up newer
      -- tools, bump the tag to a newer release from
      -- https://github.com/mason-org/mason-registry/releases and run :MasonUpdate.
      opts.registries = { "github:mason-org/mason-registry@2026-09-21-last-mile" }
      opts.ensure_installed = opts.ensure_installed or {}
      -- tree-sitter CLI is required by nvim-treesitter (main branch) to build parsers.
      if vim.fn.executable("tree-sitter") == 0 then
        table.insert(opts.ensure_installed, "tree-sitter-cli")
      end
      if not have_node then
        opts.ensure_installed = vim.tbl_filter(function(tool)
          return not vim.tbl_contains(npm_tools, tool)
        end, opts.ensure_installed)
      end
    end,
  },

  -- Markdown preview opens a browser: pointless on a remote node, so disable it.
  { "iamcco/markdown-preview.nvim", enabled = false },

  -- Treesitter parsers for the files we meet on clusters.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "cmake",
        "cpp",
        "cuda",
        "dockerfile",
        "make",
        "requirements",
        "ssh_config",
      },
    },
  },
}
