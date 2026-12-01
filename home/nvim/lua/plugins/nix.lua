return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Use the Nix-managed nil (also used by Kakoune), not Mason's binary.
        nil_ls = {
          mason = false,
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        nix = { "nixfmt" },
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "nix" },
    },
  },
}
