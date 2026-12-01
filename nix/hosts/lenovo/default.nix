{ inputs, ... }:

{
  flake.nixosConfigurations.lenovo = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };

    modules = [
      inputs.self.nixosModules.desktop
      inputs.self.nixosModules.broadcomWifi
      ./_hardware-configuration.nix
      ./_hardware.nix

      {
        networking.hostName = "lenovo";

        nixpkgs.config.allowUnfree = true;

        # Lenovo also owns the parent greeter config directories; the leaf
        # directory and keyboard_config link come from cosmicDesktop.
        systemd.tmpfiles.rules = [
          "d /var/lib/cosmic-greeter/.config 0755 cosmic-greeter cosmic-greeter -"
          "d /var/lib/cosmic-greeter/.config/cosmic 0755 cosmic-greeter cosmic-greeter -"
          "d /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp 0755 cosmic-greeter cosmic-greeter -"
        ];

        my.sshFrom = [
          "acer"
          "beelink"
        ];

        # Set this to the release used for the initial Lenovo installation.
        system.stateVersion = "26.05";
      }
    ];
  };
}
