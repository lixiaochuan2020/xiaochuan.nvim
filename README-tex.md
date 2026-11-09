# LaTeX setup (step 1: minimal editing environment)

Write LaTeX in Neovim, compile with latexmk, preview in Skim, and jump between the
source and the PDF in both directions. Nothing else is added yet: no snippets,
no grammar checking, no autosave.

New to this editor? Start with [docs/getting-started-tex.md](docs/getting-started-tex.md).

## Requirements on this Mac

| Tool | Status | Notes |
| --- | --- | --- |
| Neovim | 0.12.5 | LazyVim 16 needs >= 0.11.2 |
| TeX Live 2026 (MacTeX) | installed | gives `latexmk`, `pdflatex`, `biber`, `latexindent` |
| Skim 1.7.17 | installed with `brew install --cask skim` | PDF viewer with SyncTeX |
| texlab | installed by Mason | LaTeX language server |
| Nerd Font | JetBrainsMono / Meslo Nerd Font | select it in the terminal settings |
| tree-sitter parsers `latex`, `bibtex` | installed | built by `./install.sh` |

## Changed files

| File | What it does |
| --- | --- |
| `lazyvim.json` | Enables the LazyVim extra `lang.tex`. |
| `lazy-lock.json` | Pins `vimtex` to one commit, like every other plugin. |
| `lua/plugins/tex.lua` | Adds what the extra leaves open: Skim as viewer, latexmk output in `build/`, no quickfix pop-up for warnings. |
| `lua/config/autocmds.lua` | Turns off format-on-save for `tex`, `plaintex` and `bib` buffers. |
| `install.sh` | Separate fix: `--doctor` and the plugin restore no longer rewrite `lazy-lock.json`. |

Skim settings are stored outside this repo, in macOS preferences (see below).

### What the `lang.tex` extra already does

These are not repeated in `tex.lua`:

- Loads VimTeX at startup and does not lazy-load it, because inverse search needs a running VimTeX.
- Leaves `K` free for LSP hover. VimTeX package docs move to `<leader>K`.
- Uses `pplatex` to parse the log if it is installed, otherwise VimTeX's own `latexlog` parser.
- Sets up the texlab language server. Mason installs it.
- Adds the `latex` and `bibtex` tree-sitter parsers, and turns off tree-sitter highlighting for LaTeX so VimTeX's syntax rules are used.

### What `tex.lua` adds

```lua
vim.g.vimtex_view_method = "skim"
vim.g.vimtex_compiler_latexmk = { out_dir = "build" }
vim.g.vimtex_quickfix_open_on_warning = 0
```

- The settings live in `init`, which runs before VimTeX loads. The extra already has
  a `config` function, and a second `config` would replace it.
- VimTeX merges `out_dir` onto its own latexmk defaults, so `-synctex=1`,
  `-file-line-error` and `-interaction=nonstopmode` stay. The PDF, `.aux`, `.log`,
  `.synctex.gz` and the biber files all go to `build/`. latexmk also makes
  `build/sections/` to mirror `\input` folders.
- `vimtex_quickfix_mode` keeps VimTeX's default `2`: the list opens only when
  there are errors, and the cursor stays in the source. Warnings are still
  collected but do not open the list.

### Why format-on-save is off for LaTeX

This config formats on save (`vim.g.autoformat = true`). For `.tex` and `.bib`
there is no conform formatter, so LazyVim falls back to the LSP. texlab
formats `.tex` with `latexindent` and `.bib` with its own formatter, so every
save could reflow the whole file. The autocmd sets `vim.b.autoformat = false`
for these buffers. `<leader>cf` still formats on demand, and `<leader>uf`
toggles autoformat for the buffer.

## Skim settings

Set with `defaults write -app Skim ...`. You can see them in Skim under
Settings → Sync:

| Key | Value | Meaning |
| --- | --- | --- |
| `SKAutoCheckFileUpdate` | `true` | Check for file changes |
| `SKAutoReloadFileUpdate` | `true` | Reload without asking |
| `SKTeXEditorPreset` | `Custom` | PDF-TeX Sync preset |
| `SKTeXEditorCommand` | `/Users/lxc/.local/bin/nvim` | Full path, because GUI apps do not get the shell `PATH` |
| `SKTeXEditorArguments` | `--headless -c "VimtexInverseSearch %line '%file'"` | Asks the running Neovim to open `%file` at `%line` |

If Neovim moves to another path, update `SKTeXEditorCommand`.

## Key reference

`<localleader>` is `\`. All of these work in a `.tex` buffer. Press `\l` and
wait to see the full list.

| Keys | Action |
| --- | --- |
| `\ll` | Start/stop continuous compile (latexmk recompiles on every save) |
| `\lv` | Forward search: show the cursor line in Skim |
| `\le` | Open the quickfix list with errors and warnings |
| `]q` / `[q` | Next / previous quickfix item |
| `\lt` | Table of contents |
| `\lk` | Stop the compiler |
| `\lc` | Clean auxiliary files in `build/` |
| `\lC` | Clean everything, including the PDF |
| `<leader>K` | Package documentation for the word under the cursor |

In Skim: **Cmd+Shift+click** jumps to that line in Neovim (inverse search).

## Verification (2026-11-09)

Test project in `/tmp/tex-test`: `main.tex` pulls in `sections/intro.tex` and
`sections/method.tex` with `\input`, plus `refs.bib` (biblatex + biber), one
`\cite` and one PNG figure.

- `:checkhealth vimtex`: Vim version, Skim viewer and compiler all OK.
- texlab attaches to `.tex` buffers and is initialized.
- Headless `:VimtexCompileSS` wrote `build/main.pdf` and `build/main.synctex.gz`.
  The citation resolves to `[1]`. The project folder has only sources.
- `b:autoformat` is `false` in `.tex` and `.bib` buffers, and saving does not change them.

### Manual test of forward and inverse search

1. `cd /tmp/tex-test && nvim main.tex`
2. Press `\ll`. The first build takes a few seconds. Then `build/main.pdf` exists.
3. Open `sections/intro.tex` (for example with `gf` on the `\input` line), put
   the cursor on the "LaTeX was described by" line and press `\lv`. Skim opens
   `build/main.pdf` and marks that line in the PDF.
4. In Skim, **Cmd+Shift+click** on "Method". Neovim opens
   `sections/method.tex` at that line. Neovim must be running with the project open.
5. Edit and save a file. latexmk recompiles and Skim reloads without asking.
6. Press `\lk` to stop, then `\lc` to clean up.

In a paper repo, add `build/` to `.gitignore`.
