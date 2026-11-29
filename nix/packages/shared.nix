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
      pkgs-unstable.tailwindcss_4
      tree
      tree-sitter
    ];
  };
}
