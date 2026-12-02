{ ... }:

{
  flake.nixosModules.desktopPackages = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      brave-origin
      mpv
      qimgv
      gthumb
      wl-clipboard
    ];
  };
}
