{ ... }:

{
  flake.nixosModules.desktopPackages = { pkgs, pkgs-unstable, ... }: {
    environment.systemPackages = with pkgs; [
      pkgs-unstable.brave-origin
      mpv
      qimgv
      gthumb
      wl-clipboard
    ];
  };
}
