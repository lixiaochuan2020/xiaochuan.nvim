-- Personal key mappings, loaded on the VeryLazy event (after plugins).
-- LazyVim's defaults are documented in docs/keymaps.md together with these.
-- Rule of thumb: never shadow a core Vim key; new commands hang off <leader>.

local map = vim.keymap.set

-- Leave insert mode without reaching for <Esc>.
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })

-- System clipboard, explicit and mnemonic. Works locally and over SSH (OSC 52,
-- see options.lua). Plain y/p keep using Vim's own registers, which stay fast.
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+y$', { desc = "Yank to line end -> clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from system clipboard" })

-- Paste over a selection without overwriting the unnamed register.
map("x", "<leader>P", '"_dP', { desc = "Paste over selection (keep register)" })

-- Select the text you just pasted (handy for re-indenting with = or >).
map("n", "gp", "`[v`]", { desc = "Select last pasted text" })
