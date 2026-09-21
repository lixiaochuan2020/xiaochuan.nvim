-- Bootstrap lazy.nvim (the plugin manager) and load LazyVim plus our plugin specs.
-- LazyVim itself loads lua/config/options.lua, keymaps.lua and autocmds.lua for us.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    -- LazyVim core plugins. Extras (language packs etc.) are listed in lazyvim.json.
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- Our own additions and overrides: every file in lua/plugins/ is loaded.
    { import = "plugins" },
  },
  defaults = {
    lazy = false, -- our own plugins load at startup unless they say otherwise
    version = false, -- track git commits; lazy-lock.json pins the exact ones
  },
  -- lazy-lock.json lives next to init.lua (inside this repo) so it is versioned.
  lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json",
  install = { colorscheme = { "tokyonight", "habamax" } },
  -- Reproducibility: never phone home for updates on its own. Update deliberately
  -- with :Lazy update, then commit the new lazy-lock.json (see README).
  checker = { enabled = false },
  change_detection = { notify = false },
  -- No plugin here needs luarocks; disabling avoids a hererocks/lua5.1 requirement.
  rocks = { enabled = false },
  ui = { border = "rounded" },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
