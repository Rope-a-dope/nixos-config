{ ... }:

{
  flake.nixosModules.postgresql = { pkgs-unstable, ... }: {
    services.postgresql.package =
      pkgs-unstable.postgresql_19.withPackages (ps: [
        ps.pgvector
        ps.vectorchord
      ]);
  };
}
