{ ... }:

{
  flake.nixosModules.postgresql = { pkgs-unstable, ... }: {
    # pgvector and vectorchord are added by the Immich module.
    services.postgresql.package = pkgs-unstable.postgresql_19;
  };
}
