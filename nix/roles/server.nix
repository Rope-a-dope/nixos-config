{ config, ... }:

{
  # Headless home server. Its services are listed by the host.
  flake.nixosModules.server =
    { pkgs, ... }:
    {
      imports = with config.flake.nixosModules; [
        base
        lan
      ];

      boot.loader.systemd-boot.configurationLimit = 5;

      # Laptops open TUIOS sessions here (`tuios attach --host`), so work
      # keeps running when the laptop sleeps or its connection drops.
      environment.systemPackages = [ pkgs.tuios ];
    };
}
