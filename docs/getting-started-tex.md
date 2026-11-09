# Getting started: writing a LaTeX paper in this Neovim

A short path from "I opened nvim" to "I write my paper in it". The full key list
is in [keymaps.md](keymaps.md), and the LaTeX setup details are in
[README-tex.md](../README-tex.md).

Two keys to know first:

- `<Space>` is the **leader** key. Press it and wait: a menu shows what comes next.
- `\` is the **local leader**. VimTeX commands live under `\l` in `.tex` files.

## 1. The daily loop

```bash
cd ~/papers/my-paper
nvim main.tex
```

1. Press `\ll` once. latexmk now compiles in the background every time you save.
2. Press `\lv`. Skim opens the PDF at the line under your cursor.
3. Write. `:w` saves, latexmk rebuilds, and Skim reloads by itself.
4. If the build fails, the error list opens at the bottom. Press `Enter` on an
   error to jump to it, or use `]q` / `[q` for the next / previous one. Press `\le`
   to open the list again.
5. In Skim, **Cmd+Shift+click** a sentence to jump to it in Neovim.
6. When done, press `\lk` to stop the compiler. `\lc` cleans `build/`.

The PDF and all helper files are in `build/`. Add `build/` to the paper's `.gitignore`.

## 2. Moving around a paper

| Keys | What it does |
| --- | --- |
| `\lt` | Table of contents. `Enter` jumps to a section |
| `]]` / `[[` | Next / previous `\section` |
| `gf` | Open the file under the cursor (for example, on `\input{sections/intro}`) |
| `Ctrl-o` / `Ctrl-i` | Jump back / forward (after `gf`, `gd`, a search, ...) |
| `<Space>ff` | Find a file by name |
| `<Space>sg` | Search text in the whole project |
| `<Space>,` | Switch between open files (buffers) |
| `<Space>e` | File explorer |

## 3. What the language server (texlab) gives you

| Keys / action | What it does |
| --- | --- |
| type `\cite{` | Completion lists the keys from your `.bib` |
| type `\ref{` | Completion lists your `\label`s |
| `gd` on a `\ref` or `\cite` | Go to the label or the bib entry |
| `gr` | List every place a label or citation key is used |
| `<Space>cr` | Rename a label everywhere |
| `K` | Show what is under the cursor (for example, the bib entry) |
| `<Space>ss` | Symbols in this file: sections, figures, labels |

In the completion menu, `Ctrl-n` / `Ctrl-p` moves and `Enter` accepts.

## 4. Editing LaTeX faster (VimTeX)

These use Vim's "operator + text object" grammar: `d` delete, `c` change,
`y` yank, `v` select. `i` is "inside" and `a` is "around".

| Keys | What it does |
| --- | --- |
| `cie` / `vae` | Change inside / select around the current `\begin{...}...\end{...}` |
| `ci$` | Change the inline math between `$...$` |
| `cic` | Change the argument of a command, for example `\emph{this}` |
| `cse` | Change the environment name (for example `itemize` to `enumerate`) |
| `dse` | Delete the surrounding `\begin`/`\end` and keep the content |
| `tse` | Toggle the star: `equation` / `equation*` |
| `dsc` | Delete the surrounding command and keep its argument |
| `%` | Jump between matching `\begin`/`\end`, brackets and braces |

## 5. Useful toggles while writing

| Keys | What it does |
| --- | --- |
| `<Space>uw` | Toggle line wrap. Long paragraphs scroll sideways without it |
| `<Space>us` | Toggle spell check. `]s` jumps to the next error, `z=` suggests fixes |
| `<Space>cf` | Format this file on demand (format on save is off for `.tex` and `.bib`) |

## 6. When something goes wrong

- **The PDF does not update.** Press `\li` for VimTeX info (it shows whether the
  compiler runs). Restart the compiler with `\lk` then `\ll`.
- **Inverse search does nothing.** Neovim must be running with the project open.
  Check Skim → Settings → Sync: the preset is `Custom` and the command is
  `/Users/lxc/.local/bin/nvim`.
- **No completion or `gd`.** Press `<Space>cl` (LSP info). texlab should be attached.
- **Health check.** Run `:checkhealth vimtex`.
- **Find a key.** `<Space>sk` searches every key mapping by description.

## 7. A learning path for Neovim itself

1. Run `:Tutor` once (about 30 minutes). It covers modes, motions and editing.
2. Read "Vim in five minutes" at the top of [keymaps.md](keymaps.md).
3. Use one new thing per day from the tables above, for example `cie` or `gd`.
4. When you notice a repeated task, check `<Space>sk` first. The key often exists already.
