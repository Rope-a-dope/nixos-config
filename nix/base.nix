{ inputs, ... }:

{
  flake.nixosModules.base = { pkgs, pkgs-unstable, ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    _module.args.pkgs-unstable = import inputs.nixpkgs-unstable {
      system = pkgs.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };

    # Nix
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # User account (hosts add their own SSH keys and extra groups)
    users.users.smallv = {
      isNormalUser = true;
      shell = pkgs.fish;
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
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
    time.timeZone = "America/Los_Angeles";
    i18n.defaultLocale = "en_US.UTF-8";
    console.keyMap = "us";

    # Home Manager (hosts add their own profile imports)
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.extraSpecialArgs = {
      inherit inputs pkgs-unstable;
    };
    home-manager.users.smallv = {
      imports = [
        ../home/common.nix
        ../home/editors.nix
      ];
    };
  };
}
