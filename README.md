# xiaochuan.nvim

A small, reproducible [Neovim](https://neovim.io) setup built on
[LazyVim](https://www.lazyvim.org). Clone it on a laptop or on a cluster login node,
run one script, and you get the very same editor everywhere: the same Neovim
binary, the same plugin commits, the same language servers.

It stays close to Vim: modal editing and Vim's own keys are untouched. Everything
extra hangs off `<Space>` (the leader key) and shows up in a menu when you pause,
so there is nothing to memorise up front. **The key manual is in
[docs/keymaps.md](docs/keymaps.md).**

## What you get

| Area | Plugin(s) |
| --- | --- |
| Plugin manager | [lazy.nvim](https://github.com/folke/lazy.nvim), pinned by `lazy-lock.json` |
| Fuzzy finder, file explorer, dashboard, notifications, terminal | [snacks.nvim](https://github.com/folke/snacks.nvim) |
| Completion | [blink.cmp](https://github.com/Saghen/blink.cmp) with LSP, snippets, paths, buffer words |
| LSP + tool installer | nvim-lspconfig, [mason.nvim](https://github.com/mason-org/mason.nvim) (pinned registry) |
| Python | basedpyright (types, navigation), ruff (lint, format, import sorting), venv-selector |
| Also configured | Lua, Bash, Markdown (marksman + render-markdown), JSON, YAML, TOML, Git files, C/C++/CUDA/CMake/Makefile/Dockerfile syntax |
| Syntax, indentation, folds, text objects | nvim-treesitter (`main`), mini.ai |
| Formatting / linting | conform.nvim, nvim-lint |
| Git | gitsigns, snacks git pickers, lazygit integration (if installed) |
| Editing helpers | flash (jump anywhere), mini.pairs, ts-comments, grug-far (search/replace), todo-comments, trouble |
| UI | tokyonight, lualine, bufferline, which-key, noice |
| Sessions | persistence.nvim |

## Requirements

Mandatory on the machine running Neovim: `git`, `curl`, `tar`, and a C compiler
(`cc`/`gcc`, needed once to build tree-sitter parsers). On a cluster a
`module load gcc` usually provides the compiler.

Optional: `python3` (for the Python language server), `node` (JSON/YAML language
servers and prettier; everything else works without it), `lazygit`.

On your **local** terminal you want true-colour support and a
[Nerd Font](https://www.nerdfonts.com) so icons render (any "Nerd Font Mono" works).

## Quick start

```bash
git clone https://github.com/lixiaochuan2020/xiaochuan.nvim.git ~/xiaochuan.nvim
cd ~/xiaochuan.nvim
./install.sh
```

Then add `~/.local/bin` to your `PATH` if the script tells you to
(`export PATH="$HOME/.local/bin:$PATH"` in `~/.bashrc`), and start `nvim`.
The first start shows a dashboard; press `k` there to open the key manual.

The script needs no root and installs only into your home directory:

| Step | Where |
| --- | --- |
| Neovim v0.12.5 (pinned) | `~/.local/nvim-v0.12.5`, linked as `~/.local/bin/nvim` |
| ripgrep, fd (if missing) | `~/.local/bin` |
| This repo | symlinked as `~/.config/nvim` |
| Plugins (exact commits from `lazy-lock.json`) | `~/.local/share/nvim/lazy` |
| Language servers, formatters | `~/.local/share/nvim/mason` |
| Tree-sitter parsers | `~/.local/share/nvim/site/parser` |

Re-running `./install.sh` is safe; it skips what is already done. Expect roughly
600 MB of disk for everything.

### Options

```
./install.sh --prefix DIR      binaries under DIR instead of ~/.local
./install.sh --appname xcvim   keep your existing ~/.config/nvim; run this one as NVIM_APPNAME=xcvim nvim
./install.sh --system-nvim     use an nvim already on PATH (must be >= 0.11.2)
./install.sh --no-tools        do not download ripgrep / fd
./install.sh --no-lsp          skip language servers and parsers (install later from inside nvim)
./install.sh --no-plugins      only install Neovim and link the config
./install.sh --doctor          report what is installed and what is missing
```

On Linux x86_64 the script checks your glibc: with glibc older than 2.34 (CentOS 7,
RHEL/Rocky 8, Ubuntu 20.04) it automatically takes the official "old glibc" build,
which runs on glibc 2.17 and newer.

## Repository layout

```
init.lua                 entry point, just loads lua/config/lazy.lua
lua/config/lazy.lua      bootstraps lazy.nvim + LazyVim, lockfile and update policy
lua/config/options.lua   editor options, remote/SSH clipboard, provider settings
lua/config/keymaps.lua   personal key mappings (documented in docs/keymaps.md)
lua/config/autocmds.lua  filetype tweaks (python column guide, 2-space indents, SLURM scripts)
lua/plugins/core.lua     colorscheme, dashboard, statusline, which-key, picker options
lua/plugins/lang.lua     language servers, formatters, Mason registry pin, Node-less fallbacks
lua/xc/headless.lua      helpers install.sh runs inside `nvim --headless`
lazyvim.json             which LazyVim extras (language packs) are enabled
lazy-lock.json           exact plugin commits (the reproducibility contract)
install.sh               the installer
docs/keymaps.md          the user manual
```

## How reproducibility works

Four things are pinned, and each has one place to change it:

1. **Neovim** version: `NVIM_VERSION` at the top of `install.sh`.
2. **Plugins**: `lazy-lock.json`. `install.sh` runs `Lazy restore`, which checks out
   exactly those commits. LazyVim's own update checker is turned off.
3. **Language servers and formatters**: the Mason registry release pinned in
   `lua/plugins/lang.lua`. Mason installs the tool versions listed in that release.
4. **Feature set**: `lazyvim.json` lists the enabled LazyVim extras.

### Updating on purpose

On one machine:

```vim
:Lazy update        " update plugins, rewrites lazy-lock.json
:checkhealth        " make sure everything is still happy
```

then commit and push `lazy-lock.json`. On every other machine:

```bash
cd ~/xiaochuan.nvim && git pull && ./install.sh
```

To move language servers forward, pick a newer tag from the
[mason-registry releases](https://github.com/mason-org/mason-registry/releases), put
it in `lua/plugins/lang.lua`, run `:MasonUpdate` and then `:Mason` (press `U` to
update installed packages). Commit the change.

To move Neovim forward, change `NVIM_VERSION` in `install.sh` and re-run it.

## Customising

- **Options / keys / autocmds**: edit the files in `lua/config/`. LazyVim's defaults
  are linked at the top of each file.
- **Add a plugin**: drop a file in `lua/plugins/` returning a lazy.nvim spec, e.g.

  ```lua
  -- lua/plugins/my.lua
  return {
    { "tpope/vim-fugitive", cmd = { "Git", "G" } },
  }
  ```

  Then `:Lazy sync` and commit both the file and the updated `lazy-lock.json`.
- **Language packs**: `:LazyExtras` shows every LazyVim extra (C/C++ via clangd,
  Rust, Go, LaTeX, Julia, R, SQL, Docker, ...). Toggle with `x`; it writes
  `lazyvim.json`, which you commit. Language servers for new packs install through
  Mason on next start (or via `./install.sh`).
- **Colorscheme**: change `style` / `colorscheme` in `lua/plugins/core.lua`, or
  browse with `<Space>uC`.

## Notes for clusters

- **Login vs compute nodes**: run `./install.sh` on a login node with internet.
  Everything lands in your home directory, so compute nodes without internet
  work afterwards (the completion engine's binary is pre-downloaded too).
- **Compiler**: parsers are compiled once during install. If `cc` is missing, do
  `module load gcc` and re-run `./install.sh`.
- **No Node.js**: fine. JSON/YAML language servers and prettier are simply
  disabled; everything else (Python, Lua, Bash, Markdown, TOML) works.
- **Clipboard over SSH**: `<Space>y` copies to your *local* clipboard through the
  terminal (OSC 52). Inside tmux add `set -g set-clipboard on` and
  `set -g allow-passthrough on` to `~/.tmux.conf`. Paste with your terminal's
  paste shortcut while in insert mode.
- **Existing config**: use `./install.sh --appname xcvim` to install side by side,
  then run it as `NVIM_APPNAME=xcvim nvim`.
- **Slow home filesystems**: swap files are off and undo history is persisted;
  if startup feels slow, `:Lazy profile` shows where time goes.

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| `nvim: /lib64/libc.so.6: version GLIBC_2.34 not found` | Re-run `./install.sh`; it picks the old-glibc build. If it still fails, `conda install -c conda-forge nvim` then `./install.sh --system-nvim`. |
| Plugins missing / errors at start | `:Lazy` shows the state; `:Lazy restore` re-installs pinned commits. Needs network. |
| "No C compiler" / no highlighting | `module load gcc`, then `:TSUpdate` or `./install.sh`. |
| A language server is not running | `<Space>cl` (LSP info), `:Mason` to (re)install, `:checkhealth lspconfig`. |
| Weird icons or boxes | Install a Nerd Font in your local terminal. |
| Wrong colours | Use a true-colour terminal; `echo $TERM` should be e.g. `xterm-256color` or `tmux-256color`. |
| Copy does not reach my laptop | Terminal must support OSC 52 (iTerm2, kitty, WezTerm, Alacritty, Windows Terminal, Ghostty). In tmux see the note above. |
| `ENAMETOOLONG` or "loop or previous error loading module 'mason-…'"; `./install.sh` hangs at `:MasonUpdate` | The data dir path is too long. Neovim's bytecode cache names each file after the full module path (`/` becomes `%2f`), and macOS allows 255 bytes per file name. Use a shorter `XDG_DATA_HOME` (or a short symlink to it). |
| Anything else | `:checkhealth`, `./install.sh --doctor`, `:messages`. |

## Uninstall

```bash
rm -f ~/.config/nvim                     # the symlink (your clone stays)
rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
rm -rf ~/.local/nvim-v0.12.5 ~/.local/bin/nvim
```

## License

Xiaochuan Li’s original configuration, scripts, and documentation are licensed under [MITNC-1.0](LICENSE). Third-party material retains its original terms, including the [Apache License 2.0](LICENSE-APACHE) for inherited Apache-licensed code.
