return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Prefer Nix-managed executables over Mason's binaries.
      opts.PATH = "append"

      -- StyLua and shfmt come from Nix (home/editors.nix) on every host.
      -- Mason's StyLua build can't run on NixOS, and neither can the prebuilt
      -- codelldb debugger that the Rust extra asks for.
      opts.ensure_installed = vim.tbl_filter(function(tool)
        return tool ~= "stylua" and tool ~= "shfmt" and tool ~= "codelldb"
      end, opts.ensure_installed or {})
    end,
  },
}
