{ ... }:

{
  flake.nixosModules.desktopPackages = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      brave-origin
      tailwindcss_4
      mpv
      qimgv
      gthumb
      wl-clipboard
    ];
  };
}
