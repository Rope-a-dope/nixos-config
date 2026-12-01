{ config, ... }:

{
  # Laptops and desktops: graphical sessions, input methods, audio, and the
  # desktop Home Manager profile.
  flake.nixosModules.desktop = {
    imports = with config.flake.nixosModules; [
      base
      desktopPackages
      cosmicDesktop
      niriDesktop
      fcitx5
      localCa
    ];

    boot.loader.systemd-boot.configurationLimit = 3;

    services.pipewire = {
      enable = true;
      pulse.enable = true;
    };

    home-manager.users.smallv.imports = [ ../../home/desktop-profile.nix ];
  };
}
