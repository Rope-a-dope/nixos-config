return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        tailwindcss = {
          -- Use the Nix-managed executable, not Mason.
          mason = false,
        },
      },
    },
  },
}
