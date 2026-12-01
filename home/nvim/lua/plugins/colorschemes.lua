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
    opts = { flavour = "mocha" },
  },
  {
    "mbbill/desertEx",
    lazy = true,
  },
  {
    "neanias/everforest-nvim",
    name = "everforest",
    lazy = false,
    priority = 1000,
    opts = {
      background = "medium",
      transparent_background = false,
      italics = true,
    },
  },
  {
    "rebelot/kanagawa.nvim",
    lazy = true,
    opts = { theme = "wave" },
  },
  {
    "uhs-robert/oasis.nvim",
    lazy = true,
  },
  {
    "folke/tokyonight.nvim",
    opts = { style = "moon" },
  },
  {
    "phha/zenburn.nvim",
    lazy = true,
  },
}
