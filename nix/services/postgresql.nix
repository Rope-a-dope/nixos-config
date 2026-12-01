{ ... }:

{
  flake.nixosModules.postgresql = { pkgs, ... }: {
    # pgvector and vectorchord are added by the Immich module.
    services.postgresql.package = pkgs.postgresql_19;
  };
}
