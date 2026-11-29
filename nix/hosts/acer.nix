{ inputs, ... }:

{
  flake.nixosConfigurations.acer = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";

    specialArgs = {
      inherit inputs;
      pkgs-unstable = import inputs.nixpkgs-unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
    };

    modules = [
      inputs.self.nixosModules.diskoAcer
      inputs.self.nixosModules.acerHardware
      inputs.self.nixosModules.sops
      inputs.home-manager.nixosModules.home-manager
      inputs.self.nixosModules.sharedPackages
      inputs.self.nixosModules.podman
      inputs.self.nixosModules.kakouneEditor
      inputs.self.nixosModules.desktopPackages
      inputs.self.nixosModules.cosmicDesktop
      inputs.self.nixosModules.niriDesktop
      inputs.self.nixosModules.fcitx5
      inputs.self.nixosModules.syncthing
      inputs.self.nixosModules.tailscale

      ({ pkgs, pkgs-unstable, ... }: {
        # Nix
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];

        # Host and network
        networking.hostName = "acer";
        networking.networkmanager.enable = true;

        time.timeZone = "America/Los_Angeles";

        boot.loader.systemd-boot.configurationLimit = 3;

        systemd.tmpfiles.rules = [
          "d /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp/v1 0755 cosmic-greeter cosmic-greeter -"
          "L+ /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp/v1/keyboard_config - - - - /etc/cosmic-greeter-keyboard_config"
        ];

        environment.etc."cosmic-greeter-keyboard_config".text = ''
          (
            numlock_state: BootOn,
          )
        '';

        # User account
        users.users.smallv = {
          isNormalUser = true;
          shell = pkgs.fish;
          extraGroups = [
            "wheel"
            "networkmanager"
          ];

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
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.extraSpecialArgs = {
          inherit inputs pkgs-unstable;
        };
        home-manager.users.smallv = {
          imports = [
            ../../home/common.nix
            ../../home/cosmic.nix
            ../../home/desktop.nix
            ../../home/development.nix
            ../../home/editors.nix
            ../../home/tuios.nix
            ../../home/voxtype.nix
          ];
        };

        # Audio
        services.pipewire = {
          enable = true;
          pulse.enable = true;
        };

        services.openssh = {
          enable = true;
          settings = {
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
            PermitRootLogin = "no";
          };
        };

        # Locale
        i18n.defaultLocale = "en_US.UTF-8";
        console.keyMap = "us";

        # Preserve existing installation state
        sops.age.keyFile = "/var/lib/sops-nix/key.txt";
        system.stateVersion = "26.05";
      })
    ];
  };
}
