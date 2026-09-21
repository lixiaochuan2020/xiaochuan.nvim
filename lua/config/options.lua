-- Options are loaded by LazyVim before any plugin starts.
-- LazyVim already sets sensible defaults (relative numbers, 2-space indent, smartcase,
-- undofile, splitright/splitbelow, termguicolors, ...). See
--   https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Only deviations and cluster/remote-specific settings live here.

local opt = vim.opt
local remote = vim.env.SSH_TTY ~= nil or vim.env.SSH_CONNECTION ~= nil

-- LazyVim knobs -------------------------------------------------------------
vim.g.mapleader = " " -- <Space> is <leader>
vim.g.maplocalleader = "\\"
vim.g.autoformat = true -- format on save when a formatter/LSP is available (toggle: <leader>uf)
vim.g.snacks_animate = not remote -- animations are wasted bandwidth over SSH
vim.g.lazyvim_python_lsp = "basedpyright" -- installs via pip, no Node.js needed
vim.g.lazyvim_python_ruff = "ruff" -- linting + formatting + import sorting

-- Editing -------------------------------------------------------------------
opt.tabstop = 4 -- a <Tab> shows as 4 columns
opt.shiftwidth = 4 -- one indent level = 4 spaces (LazyVim default is 2)
opt.expandtab = true -- insert spaces, never literal tabs
opt.wrap = false -- long lines scroll horizontally instead of wrapping
opt.scrolloff = 6 -- keep some context above/below the cursor
opt.swapfile = false -- no .swp files (undo history is persisted separately)
opt.spelllang = { "en_us" }

-- Clipboard -----------------------------------------------------------------
-- Local machine: yank/paste share the system clipboard (LazyVim default).
-- Over SSH there is no system clipboard on the remote side, so we send yanks to the
-- *local* terminal with the OSC 52 escape sequence, which most modern terminals
-- (iTerm2, kitty, WezTerm, Alacritty, foot, Windows Terminal, Ghostty) accept.
-- Only explicit "+ yanks go through it (e.g. <leader>y) so ordinary yanks stay fast.
-- Pasting from the local clipboard: use your terminal's paste (Cmd/Ctrl+Shift+V)
-- while in insert mode; bracketed paste keeps indentation intact.
if remote then
  opt.clipboard = ""
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste()
    -- Terminals rarely allow reading the clipboard; fall back to the last yank.
    return { vim.fn.split(vim.fn.getreg('"'), "\n"), vim.fn.getregtype('"') }
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end

-- Providers -----------------------------------------------------------------
-- We use no remote-plugin hosts; disabling them speeds startup and silences
-- :checkhealth warnings about missing python/node/ruby/perl modules.
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
