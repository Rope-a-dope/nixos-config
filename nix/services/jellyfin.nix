{ ... }:

{
  flake.nixosModules.jellyfin = { ... }: {
    services.jellyfin = {
      enable = true;
      openFirewall = true;

      user = "jellyfin";
      group = "jellyfin";

      hardwareAcceleration = {
        enable = true;
        type = "vaapi";
        device = "/dev/dri/renderD128";
      };
    };

    users.users.jellyfin.extraGroups = [
      "video"
      "render"
    ];
  };
}
