{ inputs, ... }:

{
  flake.nixosConfigurations.acer = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };

    modules = [
      inputs.self.nixosModules.desktop
      ./_hardware-configuration.nix
      ./_hardware.nix

      (
        { pkgs, ... }:
        {
          networking.hostName = "acer";

          my.sshFrom = [ "lenovo" ];

          # Screen recording and video editing.
          programs.obs-studio.enable = true;
          environment.systemPackages = [ pkgs.kdePackages.kdenlive ];

          # Syncthing keeps its data on the second disk.
          services.syncthing.guiAddress = "127.0.0.1:8385";
          systemd.services.syncthing = {
            requires = [ "mnt-smallv.mount" ];
            after = [ "mnt-smallv.mount" ];
          };

          # Set this to the release used for the initial Acer installation.
          system.stateVersion = "26.05";
        }
      )
    ];
  };
}
