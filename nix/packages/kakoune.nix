{ ... }:

{
  flake.nixosModules.kakouneEditor = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      kakoune
    ];
  };
}
