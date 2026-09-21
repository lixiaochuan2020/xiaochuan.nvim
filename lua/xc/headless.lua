-- Headless helpers used by install.sh. Run with e.g.
--   nvim --headless -c 'lua require("xc.headless").install()'
-- Everything here blocks until finished so a shell script can rely on the exit code.
-- Nothing in this file is loaded during an interactive session.

local M = {}

local function out(msg)
  io.stdout:write(msg .. "\n")
  io.stdout:flush()
end

local failures = {} ---@type string[]

---@param ms number
---@param cond fun():boolean
local function wait(ms, cond)
  return vim.wait(ms, cond, 250)
end

--- Install every Mason package the config asks for (LSP servers, formatters,
--- the tree-sitter CLI) and wait for the installs to finish.
function M.mason()
  out("==> Mason packages")
  -- The registry must be present before nvim-lspconfig decides which servers Mason
  -- can install, so load Mason alone first and refresh synchronously.
  require("lazy").load({ plugins = { "mason.nvim" } })
  local mr = require("mason-registry")

  local refreshed, refresh_ok = false, false
  mr.refresh(function(ok)
    refreshed, refresh_ok = true, ok ~= false
  end)
  if not wait(180000, function()
    return refreshed
  end) or not refresh_ok then
    table.insert(failures, "mason registry refresh (no network?)")
    out("    FAILED to refresh the Mason registry; skipping tool installs")
    return
  end
  require("lazy").load({ plugins = { "mason-lspconfig.nvim", "nvim-lspconfig" } })

  -- Collect package names: mason.ensure_installed + LSP servers via mason-lspconfig.
  local want = {} ---@type string[]
  vim.list_extend(want, LazyVim.opts("mason.nvim").ensure_installed or {})
  local ok_settings, settings = pcall(require, "mason-lspconfig.settings")
  if ok_settings then
    local map = require("mason-lspconfig.mappings").get_mason_map().lspconfig_to_package
    for _, server in ipairs(settings.current.ensure_installed or {}) do
      if map[server] then
        table.insert(want, map[server])
      end
    end
  end
  want = LazyVim.dedup(want)
  table.sort(want)

  local pending = {} ---@type table<string, boolean>
  local function done(name, success, err)
    if not pending[name] then
      return
    end
    pending[name] = nil
    if success then
      out(("    installed  %s"):format(name))
    else
      out(("    FAILED     %s  %s"):format(name, err and tostring(err) or ""))
      table.insert(failures, "mason package " .. name)
    end
  end
  -- Installs may already have been started by LazyVim's own ensure_installed logic.
  mr:on("package:install:success", function(pkg)
    done(pkg.name, true)
  end)
  mr:on("package:install:failed", function(pkg, err)
    done(pkg.name, false, err)
  end)

  for _, name in ipairs(want) do
    local ok, pkg = pcall(mr.get_package, name)
    if not ok then
      out(("    unknown    %s"):format(name))
      table.insert(failures, "unknown mason package " .. name)
    elseif pkg:is_installed() then
      out(("    ok         %s"):format(name))
    else
      pending[name] = true
      if not pkg:is_installing() then
        out(("    installing %s"):format(name))
        pkg:install(nil, function(success, err)
          done(name, success, err)
        end)
      else
        out(("    waiting    %s"):format(name))
      end
    end
  end

  if not wait(30 * 60 * 1000, function()
    return next(pending) == nil
  end) then
    for name in pairs(pending) do
      out(("    TIMEOUT    %s"):format(name))
      table.insert(failures, "mason package " .. name .. " (timeout)")
    end
  end
end

--- Compile the tree-sitter parsers listed in the config and wait for them.
function M.treesitter()
  out("==> Treesitter parsers")
  local want = LazyVim.opts("nvim-treesitter").ensure_installed or {}
  local ok, health = LazyVim.treesitter.check()
  if not ok then
    for tool, present in pairs(health) do
      if not present then
        out(("    missing requirement: %s"):format(tool))
      end
    end
    table.insert(failures, "treesitter requirements (see above)")
    return
  end
  -- Loading the plugin runs LazyVim's config, which would kick off its own async
  -- install of missing parsers. Silence that hook while loading so we can run the
  -- install ourselves and wait for it.
  local build = LazyVim.treesitter.build
  LazyVim.treesitter.build = function() end
  require("lazy").load({ plugins = { "nvim-treesitter" } })
  LazyVim.treesitter.build = build
  local TS = require("nvim-treesitter")
  local installed = {} ---@type table<string, boolean>
  for _, lang in ipairs(TS.get_installed("parsers")) do
    installed[lang] = true
  end
  local missing = vim.tbl_filter(function(lang)
    return not installed[lang]
  end, want)
  table.sort(missing)
  if #missing == 0 then
    out(("    all %d parsers present"):format(#want))
    return
  end
  out(("    compiling %d parser(s): %s"):format(#missing, table.concat(missing, " ")))
  local task = TS.install(missing, { summary = true })
  task:wait(30 * 60 * 1000)
  out("") -- nvim-treesitter's summary line has no trailing newline
  installed = {}
  for _, lang in ipairs(TS.get_installed("parsers")) do
    installed[lang] = true
  end
  for _, lang in ipairs(missing) do
    if not installed[lang] then
      out(("    FAILED     %s"):format(lang))
      table.insert(failures, "treesitter parser " .. lang)
    end
  end
end

--- blink.cmp fetches a prebuilt fuzzy-matcher binary on first use; do it now so
--- the editor also works on nodes without internet access.
function M.blink()
  out("==> blink.cmp fuzzy matcher")
  if not LazyVim.has("blink.cmp") then
    return
  end
  require("lazy").load({ plugins = { "blink.cmp" } })
  local ok, download = pcall(require, "blink.cmp.fuzzy.download")
  if not ok then
    return
  end
  local finished, result = false, nil
  download.ensure_downloaded(function(err, impl)
    finished, result = true, err and ("error: " .. tostring(err)) or ("using " .. tostring(impl) .. " implementation")
  end)
  wait(5 * 60 * 1000, function()
    return finished
  end)
  out("    " .. (result or "timed out (blink falls back to its Lua matcher)"))
end

--- Run all steps and exit non-zero if anything failed.
function M.install()
  M.mason()
  M.treesitter()
  M.blink()
  if #failures > 0 then
    out("\nSome steps failed:")
    for _, f in ipairs(failures) do
      out("  - " .. f)
    end
    out("Re-run ./install.sh after fixing the cause, or finish inside Neovim with :Mason / :TSInstall.")
    vim.cmd("cquit 1")
  end
  out("\nAll set.")
  vim.cmd("qall!")
end

--- Print a short environment report (install.sh --doctor).
function M.doctor()
  out(("Neovim %s at %s"):format(tostring(vim.version()), vim.v.progpath))
  out("Config dir: " .. vim.fn.stdpath("config"))
  out("Data dir:   " .. vim.fn.stdpath("data"))
  for _, tool in ipairs({ "git", "rg", "fd", "fdfind", "cc", "tree-sitter", "node", "python3", "lazygit" }) do
    out(("  %-12s %s"):format(tool, vim.fn.executable(tool) == 1 and "found" or "missing"))
  end
  -- Read the filesystem rather than requiring plugins: loading them would start
  -- background installs that this short-lived process would then abandon.
  local function entries(dir, strip_ext)
    local names = {} ---@type string[]
    for name in vim.fs.dir(dir) do
      names[#names + 1] = strip_ext and vim.fn.fnamemodify(name, ":r") or name
    end
    table.sort(names)
    return names
  end
  local plugins = entries(vim.fn.stdpath("data") .. "/lazy")
  out(("Plugins (%d) in %s"):format(#plugins, vim.fn.stdpath("data") .. "/lazy"))
  local mason = entries(vim.fn.stdpath("data") .. "/mason/packages")
  out("Mason packages: " .. (#mason > 0 and table.concat(mason, ", ") or "(none)"))
  local parsers = entries(vim.fn.stdpath("data") .. "/site/parser", true)
  out(("Treesitter parsers (%d): %s"):format(#parsers, table.concat(parsers, " ")))
  vim.cmd("qall!")
end

return M
