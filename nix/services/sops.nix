{ inputs, ... }:

{
  flake.nixosModules.sops = {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    # Each host's age key; secrets are declared by the modules that use them.
    sops.age.keyFile = "/var/lib/sops-nix/key.txt";
  };
}
