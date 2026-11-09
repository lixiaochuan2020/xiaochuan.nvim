-- Personal autocommands, loaded on the VeryLazy event.
-- LazyVim already: highlights yanked text, restores cursor position, resizes splits
-- on terminal resize, closes helper windows with q, checks for file changes, and
-- enables wrap+spell for text/markdown/gitcommit buffers.

local function augroup(name)
  return vim.api.nvim_create_augroup("xc_" .. name, { clear = true })
end

-- Python: PEP 8 wants 4-space indents and an 88/79 column guide.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("python"),
  pattern = "python",
  callback = function()
    vim.opt_local.colorcolumn = "88"
  end,
})

-- Shell scripts, YAML, JSON, TOML: 2-space indent (their community default).
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("two_space"),
  pattern = { "sh", "bash", "zsh", "yaml", "json", "jsonc", "toml", "lua" },
  callback = function()
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
  end,
})

-- LaTeX/BibTeX: no format on save. texlab would run latexindent / its BibTeX
-- formatter on every write and reflow the whole file into a huge diff.
-- <leader>cf still formats on demand.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("tex_no_autoformat"),
  pattern = { "tex", "plaintex", "bib" },
  callback = function()
    vim.b.autoformat = false
  end,
})

-- Job scripts on clusters (SLURM/PBS) are shell scripts even without a .sh suffix.
vim.filetype.add({
  extension = { sbatch = "sh", slurm = "sh", pbs = "sh" },
  pattern = { [".*%.sh%.in"] = "sh" },
})

-- Don't auto-continue comments when opening a new line with o/O.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("formatoptions"),
  pattern = "*",
  callback = function()
    vim.opt_local.formatoptions:remove("o")
  end,
})
