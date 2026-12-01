{ inputs, ... }:

let
  # Public keys of smallv's machines. Hosts choose which of them may log in
  # with `my.sshFrom`.
  sshKeys = {
    lenovo = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINHDINAaY/pCQS4VsiHRqzWV9dRYgnpNC/oZTvTElpAl ropeadope2021@gmail.com";
    beelink = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOjjHxpBIjgKh13gY3DQoq/wvN0hLWoseqjJ91sdwdnp ropeadope2021@gmail.com";
    acer = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKL382w1dTlWyWU6N23PzvZ07ZPhBdfif0S57gLKFCUN ropeadope2021@gmail.com";
  };
in
{
  flake.nixosModules.userSmallv =
    {
      config,
      lib,
      pkgs,
      pkgs-unstable,
      ...
    }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      options.my.sshFrom = lib.mkOption {
        type = lib.types.listOf (lib.types.enum (builtins.attrNames sshKeys));
        default = [ ];
        description = "Machines whose SSH key may log in as smallv on this host.";
      };

      config = {
        users.users.smallv = {
          isNormalUser = true;
          shell = pkgs.fish;
          extraGroups = [
            "wheel"
            "networkmanager"
          ];
          openssh.authorizedKeys.keys = map (name: sshKeys.${name}) config.my.sshFrom;
        };

        # Home Manager (roles add their own profile imports)
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.extraSpecialArgs = {
          inherit inputs pkgs-unstable;
        };
        home-manager.users.smallv = {
          imports = [
            ../../home/common.nix
            ../../home/editors.nix
          ];
        };
      };
    };
}
