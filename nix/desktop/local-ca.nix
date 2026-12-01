{ ... }:

{
  # Trust the internal CA that Caddy on Beelink uses for *.home.arpa
  # (`tls internal`). Root "Caddy Local Authority - 2026 ECC Root", valid until
  # 2036-05-25; SHA-256 93:BF:34:F1:B7:DD:91:4B:61:65:6B:7D:07:F1:61:97:ED:18:64:C3:CB:31:68:B2:85:37:FB:0A:8D:45:2E:29.
  # Replace caddy-local-ca.crt if Caddy's data directory is ever recreated.
  flake.nixosModules.localCa =
    { pkgs, ... }:
    let
      cert = ./caddy-local-ca.crt;
      certutil = "${pkgs.nss.tools}/bin/certutil";
      nickname = "Caddy Local Authority (Beelink)";
    in
    {
      # System trust store: curl, OpenSSL and most command-line tools.
      security.pki.certificateFiles = [ cert ];

      # Chromium-based browsers such as Brave use the per-user NSS database.
      home-manager.users.smallv =
        { lib, ... }:
        {
          home.activation.trustCaddyLocalCa = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            db="$HOME/.pki/nssdb"
            run mkdir -p "$db"
            if [ ! -e "$db/cert9.db" ]; then
              run ${certutil} -N -d "sql:$db" --empty-password
            fi
            # Replace rather than add, so a changed certificate takes effect.
            run ${certutil} -D -d "sql:$db" -n "${nickname}" 2>/dev/null || true
            run ${certutil} -A -d "sql:$db" -n "${nickname}" -t "C,," -i ${cert}
          '';
        };
    };
}
