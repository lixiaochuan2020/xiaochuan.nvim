# Key manual

Everything you can press, grouped by what you want to do. Open this file inside the
editor with `k` on the dashboard, or search every mapping live with `<Space>sk`.

## How to read this

| Notation | Meaning |
| --- | --- |
| `<leader>` | the **Space** bar. `<leader>ff` means: press Space, then `f`, then `f` |
| `<C-x>` | hold Ctrl and press `x` |
| `<A-x>` | hold Alt (Option on macOS) and press `x` |
| `<S-x>` | Shift + `x` (so `<S-h>` is just `H`) |
| `<CR>` `<Esc>` `<Tab>` `<BS>` | Enter, Escape, Tab, Backspace |
| n / i / v / x / t | Normal, Insert, Visual, Visual (incl. select), Terminal mode |

**Discoverability**: press `<Space>` and wait half a second; a menu (which-key) lists
every group and key. The same works after `g`, `z`, `[`, `]`, `"` and `'`.
`<Space>sk` opens a searchable list of all keymaps. `<Space>sh` searches the
built-in help; `:h <topic>` opens it directly.

## Vim in five minutes (nothing here is changed by this config)

Vim is modal. You spend most of your time in **Normal** mode issuing commands, and
drop into **Insert** mode only to type text. `<Esc>` (or `jk`, see below) returns to
Normal mode from anywhere.

**Move** (Normal mode):

| Key | Moves |
| --- | --- |
| `h` `j` `k` `l` | left, down, up, right |
| `w` / `b` / `e` | next word start / previous word start / word end (`W` `B` `E` for whitespace-separated words) |
| `0` / `^` / `$` | line start / first non-blank / line end |
| `gg` / `G` / `42G` | file top / bottom / line 42 |
| `{` / `}` | previous / next blank line (paragraph) |
| `%` | matching bracket |
| `f x` / `t x` / `;` / `,` | to next `x` / until next `x` / repeat / repeat backwards |
| `<C-d>` / `<C-u>` | half page down / up |
| `<C-o>` / `<C-i>` | back / forward in jump history |
| `/pattern` `?pattern` then `n` / `N` | search forward / backward, next / previous match (`*` searches the word under the cursor) |
| `s` | **flash**: type a few characters, then the label that appears to jump there (plugin) |

**Operate**: an operator followed by a motion or text object.

| Operator | Does |
| --- | --- |
| `d` / `c` / `y` | delete / change (delete then insert) / yank (copy) |
| `p` / `P` | paste after / before |
| `>` / `<` / `=` | indent / unindent / auto-indent |
| `gu` / `gU` / `~` | lower-case / upper-case / toggle case |
| `gc` | toggle comment (plugin); `gcc` for the current line |
| `.` | repeat the last change |
| `u` / `<C-r>` | undo / redo |

Doubling an operator applies it to the line: `dd`, `cc`, `yy`, `>>`. A count goes
in front: `3dd`, `2w`, `5j`.

**Text objects** (use after an operator or in Visual mode, `i` = inside, `a` = around):

| Object | Selects |
| --- | --- |
| `iw` / `aw` | word |
| `is` / `as`, `ip` / `ap` | sentence, paragraph |
| `i"` `i'` `` i` `` / `a"` ... | quoted string (`q` matches any quote: `iq`) |
| `i(` `i[` `i{` `i<` or `ib` | brackets (`b` matches any bracket) |
| `it` / `at` | HTML/XML tag |
| `if` / `af` | function (treesitter) |
| `ic` / `ac` | class (treesitter) |
| `io` / `ao` | block / conditional / loop (treesitter) |
| `ia` / `aa` | function argument |
| `iu` / `au` | function call |
| `ig` / `ag` | whole buffer |
| `id` / `ad` | a number |
| `ie` / `ae` | word by case (`camelCase` parts) |
| `in…` / `il…` | the **next** / **last** object, e.g. `cinq` changes the next quoted string |

Examples: `ciw` change word, `da(` delete brackets and contents, `yif` copy a
function body, `vip` select a paragraph, `>ap` indent a paragraph.

**Visual mode**: `v` characters, `V` lines, `<C-v>` block. Then use motions to
extend and an operator to act. `gv` reselects the last selection. In Visual mode
`<` / `>` keep the selection so you can repeat them.

**Windows, buffers, tabs**: a *buffer* is an open file, a *window* is a viewport on
a buffer, a *tab* is a layout of windows. See the tables below for the shortcuts.

**Command line**: `:w` save, `:q` quit, `:wq`, `:q!` discard, `:e file` open,
`:%s/old/new/g` replace in file (live preview), `:h topic` help, `:42` go to
line 42. `<Space>:` searches the command history.

## Keys added by this config

| Key | Mode | Does |
| --- | --- | --- |
| `jk` | i | leave Insert mode (same as `<Esc>`) |
| `<leader>y` | n, x | yank to the **system** clipboard (also over SSH, via OSC 52) |
| `<leader>Y` | n | yank to end of line into the system clipboard |
| `<leader>p` | n, x | paste from the system clipboard |
| `<leader>P` | x | paste over a selection without losing the register |
| `gp` | n | select the text you just pasted |

Locally, ordinary `y`/`p` already use the system clipboard. Over SSH they use Vim's
own registers (fast); use `<leader>y` when the text must reach your laptop.

## General

| Key | Mode | Does |
| --- | --- | --- |
| `<C-s>` | n, i, v | save file |
| `<Esc>` | n, i | also clears search highlighting |
| `<leader>qq` | n | quit everything |
| `<leader>l` | n | plugin manager (`:Lazy`) |
| `<leader>L` | n | LazyVim changelog |
| `<leader>cm` | n | Mason (language server installer) |
| `<leader>e` / `<leader>E` | n | file explorer at project root / current directory |
| `<leader>ft` / `<leader>fT` | n | floating terminal at project root / cwd |
| `<C-/>` | n, t | toggle the terminal |
| `<Esc><Esc>` | t | terminal: back to Normal mode (then `q` hides it) |
| `<leader>.` / `<leader>S` | n | scratch buffer (toggle / pick) |
| `<leader>n` | n | notification history; `<leader>un` dismisses all |
| `<leader>ur` | n | redraw, clear highlights, refresh diff |
| `<leader>K` | n | run `keywordprg` (man page / help for word under cursor) |
| `<A-j>` / `<A-k>` | n, i, v | move line(s) down / up |
| `gco` / `gcO` | n | add a comment line below / above |
| `<leader>ui` / `<leader>uI` | n | inspect highlight / treesitter tree under cursor |

## Windows, buffers, tabs

| Key | Does |
| --- | --- |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | jump to window left / down / up / right |
| `<C-Up>` `<C-Down>` `<C-Left>` `<C-Right>` | resize window |
| `<leader>-` / `<leader>\|` | split below / split right |
| `<leader>wd` | close window |
| `<leader>wm` / `<leader>uZ` | maximise window (toggle) |
| `<leader>uz` | zen mode |
| `<S-h>` / `<S-l>` (`[b` / `]b`) | previous / next buffer |
| `[B` / `]B` | move buffer left / right in the tab bar |
| `<leader>bb` or `<leader>\`` | switch to the other buffer |
| `<leader>bd` / `<leader>bD` | close buffer / close buffer and window |
| `<leader>bo` | close all other buffers |
| `<leader>bi` | close buffers not visible in any window |
| `<leader>bl` / `<leader>br` | close buffers to the left / right |
| `<leader>bp` / `<leader>bP` | pin buffer / close non-pinned buffers |
| `<leader>bj` | pick a buffer by letter |
| `<leader><Tab><Tab>` | new tab |
| `<leader><Tab>]` / `<leader><Tab>[` | next / previous tab |
| `<leader><Tab>d` / `<leader><Tab>o` | close tab / close other tabs |
| `<leader><Tab>f` / `<leader><Tab>l` | first / last tab |

## Find files (`<leader>f`) and search (`<leader>s`)

| Key | Does |
| --- | --- |
| `<leader><Space>` or `<leader>ff` | find files in the project root |
| `<leader>fF` | find files in the current directory |
| `<leader>fg` | find git-tracked files |
| `<leader>fr` / `<leader>fR` | recent files (all / cwd) |
| `<leader>fb` / `<leader>fB` | open buffers (/ including hidden) |
| `<leader>fc` | find a file of this config |
| `<leader>fn` | new empty file |
| `<leader>fp` | projects |
| `<leader>,` | switch buffer |
| `<leader>/` or `<leader>sg` | grep the project (`<leader>sG` for cwd) |
| `<leader>sw` / `<leader>sW` | grep the word under cursor or the selection (root / cwd) |
| `<leader>sb` | fuzzy lines in the current buffer |
| `<leader>sB` | grep open buffers |
| `<leader>sr` | search and replace across files (grug-far) |
| `<leader>ss` / `<leader>sS` | symbols in file / workspace (LSP) |
| `<leader>sd` / `<leader>sD` | diagnostics (all / buffer) |
| `<leader>st` / `<leader>sT` | TODO comments (all / only TODO, FIX, FIXME) |
| `<leader>sh` / `<leader>sH` | help pages / highlight groups |
| `<leader>sk` | **keymaps** |
| `<leader>sc` / `<leader>:` / `<leader>sC` | command history / commands |
| `<leader>sm` / `<leader>sM` | marks / man pages |
| `<leader>sj` | jump list |
| `<leader>sq` / `<leader>sl` | quickfix / location list |
| `<leader>su` | undo tree |
| `<leader>sa` | autocommands |
| `<leader>si` | icons |
| `<leader>sp` | plugin specs |
| `<leader>sR` | resume the last picker |
| `<leader>uC` | colorschemes (preview live) |

### Inside a picker

| Key | Does |
| --- | --- |
| type | filter; `<A-r>` toggles regex, `<C-g>` toggles live grep |
| `<C-j>` / `<C-k>` or `<Down>` / `<Up>` | move in the list (`<C-n>` / `<C-p>` too) |
| `<CR>` | open |
| `<C-s>` / `<C-v>` / `<C-t>` | open in split / vertical split / new tab |
| `<S-CR>` | pick a window to open in |
| `<Tab>` / `<S-Tab>` | select several items; `<C-a>` selects all |
| `<C-q>` | send results (or selection) to the quickfix list |
| `<C-f>` / `<C-b>` | scroll the preview |
| `<C-d>` / `<C-u>` | scroll the list |
| `<A-p>` / `<A-m>` | toggle preview / maximise |
| `<A-h>` / `<A-i>` | toggle hidden / git-ignored files |
| `<C-r><C-w>` | insert the word under the cursor into the prompt |
| `/` | move focus between prompt and list; `?` shows all picker keys |
| `<Esc>` or `q` | close |

### Inside the file explorer (`<leader>e`)

| Key | Does |
| --- | --- |
| `l` / `<CR>` | open file / expand directory |
| `h` | collapse directory |
| `<BS>` | go up one directory; `.` sets the directory under the cursor as root |
| `a` | add file (end the name with `/` for a directory) |
| `d` | delete |
| `r` | rename |
| `c` / `m` | copy / move |
| `y` / `p` | yank / paste files |
| `o` | open with the system application |
| `P` | toggle preview |
| `u` | refresh |
| `I` / `H` | toggle git-ignored / hidden files |
| `Z` | collapse everything |
| `<leader>/` | grep in the directory under the cursor |
| `<C-t>` | open a terminal there |
| `]g` `[g` / `]d` `[d` / `]e` `[e` | next / previous git change / diagnostic / error |
| `q` | close |

## Code and LSP (`<leader>c`, `g…`)

| Key | Mode | Does |
| --- | --- | --- |
| `gd` / `gD` | n | go to definition / declaration |
| `gr` | n | references |
| `gI` / `gy` | n | go to implementation / type definition |
| `K` | n | hover documentation |
| `gK` / `<C-k>` | n / i | signature help |
| `<leader>ca` / `<leader>cA` | n, x | code action / source action |
| `<leader>cr` / `<leader>cR` | n | rename symbol / rename file |
| `<leader>cf` | n, x | format buffer or selection (also on save; toggle with `<leader>uf`) |
| `<leader>co` | n | organise imports |
| `<leader>cd` | n | show diagnostics for the line |
| `<leader>cl` | n | LSP info |
| `<leader>cs` / `<leader>cS` | n | symbols outline / LSP references view (Trouble) |
| `<leader>cc` / `<leader>cC` | n | run / refresh code lens |
| `<leader>cv` | n | select a Python virtualenv (`:VenvSelect`) |
| `]d` / `[d` | n | next / previous diagnostic |
| `]e` / `[e`, `]w` / `[w` | n | next / previous error, warning |
| `]]` / `[[` | n | next / previous reference of the word under cursor |
| `]f` / `[f`, `]c` / `[c`, `]a` / `[a` | n | next / previous function, class, argument (uppercase for the end) |
| `<leader>xx` / `<leader>xX` | n | diagnostics list (project / buffer) |
| `<leader>xq` / `<leader>xl` | n | quickfix / location list |
| `<leader>xQ` / `<leader>xL` | n | the same in Trouble |
| `<leader>xt` / `<leader>xT` | n | TODO comments in Trouble |
| `]q` / `[q` | n | next / previous quickfix item |
| `]t` / `[t` | n | next / previous TODO comment |

## Completion (Insert mode)

Suggestions appear as you type.

| Key | Does |
| --- | --- |
| `<C-n>` / `<C-p>` or `<Down>` / `<Up>` | next / previous suggestion |
| `<CR>` or `<C-y>` | accept |
| `<C-e>` | dismiss |
| `<C-Space>` | open the menu / toggle documentation |
| `<C-b>` / `<C-f>` | scroll documentation |
| `<Tab>` / `<S-Tab>` | jump to the next / previous snippet field |
| `<C-k>` | signature help |

Auto-pairs: typing `(` inserts `()`; `<CR>` between brackets indents; Backspace
removes a pair.

## Git (`<leader>g`, hunks under `<leader>gh`)

| Key | Does |
| --- | --- |
| `<leader>gg` / `<leader>gG` | lazygit (project root / cwd), if `lazygit` is installed |
| `<leader>gs` / `<leader>gS` | git status / stash |
| `<leader>gd` / `<leader>gD` | changed hunks / diff against origin |
| `<leader>gl` / `<leader>gL` | git log (root / cwd) |
| `<leader>gf` | history of the current file |
| `<leader>gb` | blame the current line |
| `<leader>gB` / `<leader>gY` | open / copy the URL of the file on GitHub |
| `]h` / `[h`, `]H` / `[H` | next / previous, last / first hunk |
| `<leader>ghs` / `<leader>ghr` | stage / reset hunk (also in Visual mode) |
| `<leader>ghS` / `<leader>ghR` | stage / reset buffer |
| `<leader>ghu` | undo stage hunk |
| `<leader>ghp` | preview hunk inline |
| `<leader>ghb` / `<leader>ghB` | blame line / buffer |
| `<leader>ghd` / `<leader>ghD` | diff this / against last commit |
| `ih` | text object: the hunk |

## Jump with flash

| Key | Mode | Does |
| --- | --- | --- |
| `s` | n, x, o | type characters, then the label to jump |
| `S` | n, x, o | select a treesitter node (function, block ...) by label |
| `r` | o | remote operation: `yr` + jump + text object yanks from elsewhere |
| `R` | o, x | treesitter search |
| `<C-s>` | in `/` search | toggle flash labels while searching |

## Toggles (`<leader>u`)

| Key | Toggles |
| --- | --- |
| `<leader>uf` / `<leader>uF` | format on save (global / buffer) |
| `<leader>us` | spell check |
| `<leader>uw` | line wrap |
| `<leader>ul` / `<leader>uL` | line numbers / relative numbers |
| `<leader>ud` | diagnostics |
| `<leader>uh` | inlay hints |
| `<leader>uc` | conceal (markdown markup) |
| `<leader>um` | rendered markdown |
| `<leader>uT` | treesitter highlighting |
| `<leader>ub` | dark / light background |
| `<leader>ug` | indent guides |
| `<leader>uD` | dim inactive code |
| `<leader>ua` / `<leader>uS` | animations / smooth scroll |
| `<leader>uA` | tab line |
| `<leader>uC` | colorscheme picker |
| `<leader>un` | dismiss notifications |

## Sessions (`<leader>q`)

| Key | Does |
| --- | --- |
| `<leader>qs` | restore the session for this directory |
| `<leader>ql` | restore the last session |
| `<leader>qS` | pick a session |
| `<leader>qd` | do not save the current session on exit |
| `<leader>qq` | quit all |

Sessions are saved automatically on exit; the dashboard's `s` restores one.

## Useful commands

| Command | Does |
| --- | --- |
| `:Lazy` | plugin manager: `I` install, `U` update, `R` restore to lock file, `X` clean, `P` profile |
| `:LazyExtras` | enable / disable LazyVim language packs (writes `lazyvim.json`) |
| `:LazyHealth` / `:checkhealth` | health report |
| `:Mason` | language servers and formatters: `i` install, `X` uninstall, `U` update all |
| `:TSInstall <lang>` / `:TSUpdate` | tree-sitter parsers |
| `:ConformInfo` | which formatter runs for this buffer |
| `:VenvSelect` | choose a Python environment |
| `:messages` | recent messages, useful after an error |
| `:Inspect` | highlight groups under the cursor |
