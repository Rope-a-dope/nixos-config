{ ... }:

{
  flake.nixosModules.sharedPackages =
    { pkgs, ... }:
    {
      programs.fish.enable = true;

      environment.systemPackages = with pkgs; [
        git
        fastfetch
        flirt
        moreutils
        neovim
      ];

      # Neovim is the default editor for every shell (overrides NixOS's mkDefault "nano").
      environment.variables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };
    };
}
