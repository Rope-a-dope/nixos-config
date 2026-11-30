{ inputs, ... }:

{
  flake.nixosConfigurations.acer = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";

    specialArgs = {
      inherit inputs;
    };

    modules = [
      inputs.self.nixosModules.acerHardware
      inputs.self.nixosModules.base
      inputs.self.nixosModules.sops
      inputs.self.nixosModules.sharedPackages
      inputs.self.nixosModules.podman
      inputs.self.nixosModules.kakouneEditor
      inputs.self.nixosModules.desktopPackages
      inputs.self.nixosModules.cosmicDesktop
      inputs.self.nixosModules.niriDesktop
      inputs.self.nixosModules.fcitx5
      inputs.self.nixosModules.syncthing
      inputs.self.nixosModules.tailscale

      ({ ... }: {
        # Host and network
        networking.hostName = "acer";
        networking.networkmanager.enable = true;

        boot.loader.systemd-boot.configurationLimit = 3;

        # User account
        users.users.smallv = {
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINHDINAaY/pCQS4VsiHRqzWV9dRYgnpNC/oZTvTElpAl ropeadope2021@gmail.com"
          ];
        };

        services.syncthing.guiAddress = "127.0.0.1:8385";

        systemd.services.syncthing = {
          requires = [ "mnt-smallv.mount" ];
          after = [ "mnt-smallv.mount" ];
        };
        # Home Manager
        home-manager.users.smallv = {
          imports = [
            ../../home/desktop-profile.nix
          ];
        };

        # Audio
        services.pipewire = {
          enable = true;
          pulse.enable = true;
        };

        # Preserve existing installation state
        sops.age.keyFile = "/var/lib/sops-nix/key.txt";
        system.stateVersion = "26.05";
      })
    ];
  };
}
