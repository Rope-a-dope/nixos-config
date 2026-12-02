-- Only tokyonight and catppuccin load at startup (lazy = false), so that
-- `:colorscheme <Tab>` and the colorscheme picker list them: both only see
-- plugins on the runtimepath. Everforest stays lazy; LazyVim's `colorscheme`
-- option below loads and applies it at startup.
return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "everforest",
    },
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    opts = { flavour = "mocha" },
  },
  {
    "neanias/everforest-nvim",
    name = "everforest",
    lazy = true,
    opts = {
      background = "medium",
      transparent_background = false,
      italics = true,
    },
  },
  {
    "folke/tokyonight.nvim",
    lazy = false,
    opts = { style = "moon" },
  },
}
