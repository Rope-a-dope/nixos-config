{ ... }:

{
  flake.nixosModules.sharedPackages = { pkgs, pkgs-unstable, ... }: {
    programs.fish.enable = true;

    environment.systemPackages = with pkgs; [
      gcc
      git
      fastfetch
      flirt
      moreutils
      pkgs-unstable.neovim
      nixfmt
      tree
      tree-sitter
    ];

    # Neovim is the default editor for every shell (overrides NixOS's mkDefault "nano").
    environment.variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
}
