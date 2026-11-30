{ inputs, ... }:

{
  flake.nixosModules.niriDesktop = { ... }: {
    programs.niri.enable = true;

    services.power-profiles-daemon.enable = true;
    services.system76-scheduler.enable = false;
    
    home-manager.sharedModules = [
      inputs.voxtype.homeManagerModules.default
    ];
  };
}
