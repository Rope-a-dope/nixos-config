{ inputs, ... }:

{
  flake.nixosConfigurations.lenovo = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";

    specialArgs = {
      inherit inputs;
    };

    modules = [
      inputs.self.nixosModules.broadcomWifi
      inputs.self.nixosModules.lenovoHardware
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
        nixpkgs.config.allowUnfree = true;

        networking.hostName = "lenovo";
        networking.networkmanager.enable = true;

        boot.loader.systemd-boot.configurationLimit = 3;

        # Lenovo also owns the parent greeter config directories; the leaf
        # directory and keyboard_config link come from cosmicDesktop.
        systemd.tmpfiles.rules = [
          "d /var/lib/cosmic-greeter/.config 0755 cosmic-greeter cosmic-greeter -"
          "d /var/lib/cosmic-greeter/.config/cosmic 0755 cosmic-greeter cosmic-greeter -"
          "d /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp 0755 cosmic-greeter cosmic-greeter -"
        ];

        users.users.smallv = {
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKL382w1dTlWyWU6N23PzvZ07ZPhBdfif0S57gLKFCUN ropeadope2021@gmail.com"
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOjjHxpBIjgKh13gY3DQoq/wvN0hLWoseqjJ91sdwdnp ropeadope2021@gmail.com"
          ];
        };

        home-manager.users.smallv = {
          imports = [
            ../../home/desktop-profile.nix
          ];
        };

        services.pipewire = {
          enable = true;
          pulse.enable = true;
        };

        # Set this to the release used for the initial Lenovo installation.
        sops.age.keyFile = "/var/lib/sops-nix/key.txt";
        system.stateVersion = "26.05";
      })
    ];
  };
}
