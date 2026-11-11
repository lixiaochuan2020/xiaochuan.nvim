-- LaTeX. The base comes from LazyVim's lang.tex extra (enabled in lazyvim.json),
-- which already loads VimTeX at startup (needed for inverse search), sets up the
-- texlab LSP, adds the latex/bibtex tree-sitter parsers and frees K for LSP hover.
-- This file only adds what the extra leaves open: viewer, build dir, quickfix.
return {
  {
    "lervag/vimtex",
    -- `init` runs before VimTeX loads, so the globals are set when it reads them.
    -- The extra already uses `config`; a second `config` here would replace it.
    init = function()
      -- Forward search (<localleader>lv) opens the PDF in Skim at the cursor line.
      -- Skim is macOS-only (VimTeX checks for it via osascript and errors
      -- elsewhere), so other systems keep VimTeX's default viewer.
      if vim.fn.has("mac") == 1 then
        vim.g.vimtex_view_method = "skim"
      end
      -- Merged onto VimTeX's latexmk defaults (-synctex=1 etc.): aux files and
      -- the PDF go to build/, so the project folder holds only sources.
      vim.g.vimtex_compiler_latexmk = { out_dir = "build" }
      -- quickfix_mode keeps its default 2: open only on errors, keep the cursor.
      -- Warnings stay in the list (<localleader>le) but do not pop it open.
      vim.g.vimtex_quickfix_open_on_warning = 0
    end,
  },
}
