{ config, ... }:

{
  # Headless home server. Its services are listed by the host.
  flake.nixosModules.server = {
    imports = with config.flake.nixosModules; [
      base
      lan
    ];

    boot.loader.systemd-boot.configurationLimit = 5;
  };
}
