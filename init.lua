-- Entry point. Everything else lives under lua/.
--
--   lua/config/lazy.lua     bootstraps lazy.nvim and LazyVim (the plugin framework)
--   lua/config/options.lua  editor options (loaded by LazyVim before plugins)
--   lua/config/keymaps.lua  personal key mappings (see docs/keymaps.md)
--   lua/config/autocmds.lua personal autocommands
--   lua/plugins/*.lua       plugin additions / overrides
--   lazyvim.json            which LazyVim "extras" (language packs) are enabled
--   lazy-lock.json          exact plugin commits; `install.sh` installs exactly these
require("config.lazy")
