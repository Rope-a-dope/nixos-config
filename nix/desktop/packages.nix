{ ... }:

{
  flake.nixosModules.desktopPackages = { pkgs, pkgs-unstable, ... }: {
    environment.systemPackages = with pkgs; [
      pkgs-unstable.brave-origin
      pkgs-unstable.tailwindcss_4
      mpv
      qimgv
      gthumb
      wl-clipboard
    ];
  };
}
