{ config, inputs, ... }:

{
  # Every host: account, Nix, SSH, locale, and the services all machines run.
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      imports = with config.flake.nixosModules; [
        userSmallv
        sops
        sharedPackages
        podman
        syncthing
        tailscale
      ];

      # Unfree packages are allowed everywhere, from both package sets.
      nixpkgs.config.allowUnfree = true;
      _module.args.pkgs-unstable = import inputs.nixpkgs-unstable {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };

      # Nix
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      networking.networkmanager.enable = true;

      services.openssh = {
        enable = true;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
        };
      };

      # Locale
      time.timeZone = "America/Los_Angeles";
      i18n.defaultLocale = "en_US.UTF-8";
      console.keyMap = "us";
    };
}
