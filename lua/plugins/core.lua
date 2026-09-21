-- Look & feel and small quality-of-life overrides of LazyVim's core plugins.
-- Reference for the option shapes: https://www.lazyvim.org/plugins
return {
  -- Colorscheme. tokyonight ships with LazyVim; "storm"/"night"/"moon"/"day".
  { "folke/tokyonight.nvim", opts = { style = "night" } },
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight" } },

  -- Start screen: a compact header and the actions we actually use.
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = table.concat({
            "                                             ",
            "   ██╗  ██╗ ██████╗   ███╗   ██╗██╗   ██╗██╗███╗   ███╗",
            "   ╚██╗██╔╝██╔════╝   ████╗  ██║██║   ██║██║████╗ ████║",
            "    ╚███╔╝ ██║        ██╔██╗ ██║██║   ██║██║██╔████╔██║",
            "    ██╔██╗ ██║        ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║",
            "   ██╔╝ ██╗╚██████╗██╗██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║",
            "   ╚═╝  ╚═╝ ╚═════╝╚═╝╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝",
          }, "\n"),
          -- stylua: ignore
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = " ", key = "e", desc = "File Explorer", action = ":lua Snacks.explorer()" },
            { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
            { icon = " ", key = "s", desc = "Restore Session", section = "session" },
            { icon = "󰒲 ", key = "L", desc = "Lazy (plugins)", action = ":Lazy" },
            { icon = " ", key = "k", desc = "Key Manual", action = ":edit " .. vim.fn.stdpath("config") .. "/docs/keymaps.md" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
      },
      -- Notifications: shorter lifetime so they get out of the way.
      notifier = { timeout = 2500 },
      -- Fast, dependency-free picker (no fzf/telescope needed). Show hidden files.
      picker = {
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = { hidden = true },
        },
      },
    },
  },

  -- Statusline: hide the clock, show the LSP-free essentials.
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.sections.lualine_z = { { "location", padding = { left = 0, right = 1 } } }
    end,
  },

  -- which-key: show the popup a little sooner and label our custom groups.
  {
    "folke/which-key.nvim",
    opts = {
      preset = "modern",
      spec = {
        { "<leader>y", desc = "Yank to system clipboard", mode = { "n", "x" } },
        { "<leader>p", desc = "Paste from system clipboard", mode = { "n", "x" } },
      },
    },
  },
}
