{ ... }:

{
  flake.nixosModules.podman = { pkgs, ... }: {
    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
    };

    virtualisation.containers.registries.settings.unqualified-search-registries = [
      "docker.io"
    ];

    environment.systemPackages = with pkgs; [
      podman-compose
    ];
  };
}
