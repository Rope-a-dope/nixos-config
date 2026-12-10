{ ... }:

{
  flake.nixosModules.desktopPackages = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      brave-origin
      mpv
      qimgv
      rustdesk-flutter
      gthumb
      wl-clipboard
    ];
  };
}
