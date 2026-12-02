{ ... }:

{
  # outside_inside (Phoenix/Ash), reached through Caddy at
  # https://outside-inside.home.arpa. Its releases are built here from
  # ~/Projects/outside_inside with `outside-inside-deploy`; the release itself
  # is described in that project's docs/deployment.md.
  #
  #   /srv/outside_inside/releases/<stamp>  releases, written by smallv
  #   /srv/outside_inside/current           the release the service runs
  #   /srv/outside_inside/media             MEDIA_ROOT, written by smallv
  #   /var/lib/outside_inside               the app's own state and secrets
  flake.nixosModules.outsideInside =
    { lib, pkgs, ... }:
    let
      user = "outside_inside";
      root = "/srv/outside_inside";
      stateDir = "/var/lib/outside_inside";

      # Shared by the service and the admin commands.
      envFile = pkgs.writeText "outside-inside.env" ''
        DATABASE_URL=ecto://${user}@localhost/${user}?socket_dir=/run/postgresql
        PHX_HOST=outside-inside.home.arpa
        CANONICAL_HOST=smallv.fyi
        MEDIA_ROOT=${root}/media
        PORT=4000
        RELEASE_TMP=${stateDir}/tmp
        LANG=C.UTF-8
      '';

      # Runs one of the release's commands as the app. The secret key base and
      # the distribution cookie are made on first use and kept in the state
      # directory: nothing off this machine needs them, and losing them only
      # signs everyone out.
      run = pkgs.writeShellScript "outside-inside-run" ''
        set -eu
        # The release's own scripts call these.
        export PATH=${
          lib.makeBinPath (
            with pkgs;
            [
              coreutils
              gawk
              gnugrep
              gnused
            ]
          )
        }

        secret() {
          if [ ! -s "${stateDir}/$1" ]; then
            (umask 077; ${pkgs.openssl}/bin/openssl rand -hex "$2" > "${stateDir}/$1")
          fi
          cat "${stateDir}/$1"
        }
        SECRET_KEY_BASE=$(secret secret_key_base 64)
        RELEASE_COOKIE=$(secret cookie 32)
        export SECRET_KEY_BASE RELEASE_COOKIE

        case "$1" in
          server | migrate | seed | status) exec ${root}/current/bin/"$1" ;;
          remote) exec ${root}/current/bin/${user} remote ;;
          *) echo "outside-inside: unknown command $1" >&2; exit 2 ;;
        esac
      '';

      # `outside-inside migrate|seed|status|remote`: the release's admin
      # commands, run as the app with the service's environment.
      admin = pkgs.writeShellScriptBin "outside-inside" ''
        set -eu
        case "''${1-}" in
          migrate | seed | status | remote) ;;
          *) echo "usage: outside-inside migrate|seed|status|remote" >&2; exit 2 ;;
        esac
        exec sudo systemd-run --quiet --pty --wait --collect \
          --uid=${user} --gid=${user} \
          --property=EnvironmentFile=${envFile} \
          --working-directory=${stateDir} \
          ${run} "$1"
      '';

      # `outside-inside-deploy [checkout]`: build a release from the checkout
      # (~/Projects/outside_inside by default), switch to it and restart the
      # service, which migrates before it starts.
      deploy = pkgs.writeShellScriptBin "outside-inside-deploy" ''
        set -eu
        src=''${1:-$HOME/Projects/outside_inside}
        dest=${root}/releases/$(date +%Y%m%d-%H%M%S)

        cd "$src"
        export MIX_ENV=prod
        mix deps.get --only prod
        mix assets.deploy
        mix release --overwrite --path "$dest"

        # The release carries a copy of this Erlang, which links against
        # other Nix store paths. Keep them from garbage collection for as
        # long as the release exists.
        erlang=$(elixir -e 'IO.write(:code.root_dir())' | cut -d/ -f1-4)
        nix-store --realise "$erlang" --add-root "$dest/.gcroot-erlang" > /dev/null

        ln -sfn "releases/$(basename "$dest")" ${root}/current.new
        mv -T ${root}/current.new ${root}/current
        sudo systemctl restart outside-inside
        systemctl --no-pager --lines=0 status outside-inside

        # Keep the five newest releases.
        ls -1d ${root}/releases/*/ | head -n -5 | xargs -r rm -rf
      '';
    in
    {
      users.users.${user} = {
        isSystemUser = true;
        group = user;
      };
      users.groups.${user} = { };

      # The app logs in over the local socket as its own system user (peer
      # authentication), so there is no database password.
      services.postgresql = {
        enable = true;
        ensureDatabases = [ user ];
        ensureUsers = [
          {
            name = user;
            ensureDBOwnership = true;
          }
        ];
      };

      systemd.tmpfiles.settings."10-outside-inside" =
        let
          smallvDir = {
            d = {
              user = "smallv";
              group = "users";
              mode = "0755";
            };
          };
        in
        {
          ${root} = smallvDir;
          "${root}/releases" = smallvDir;
          "${root}/media" = smallvDir;
        };

      environment.systemPackages = [
        admin
        deploy
      ];

      systemd.services.outside-inside = {
        description = "outside_inside";
        wantedBy = [ "multi-user.target" ];
        requires = [ "postgresql.service" ];
        after = [
          "network.target"
          "postgresql.service"
        ];
        # Nothing to run until the first deploy.
        unitConfig.ConditionPathExists = "${root}/current/bin/server";

        serviceConfig = {
          User = user;
          Group = user;
          EnvironmentFile = envFile;
          StateDirectory = "outside_inside outside_inside/tmp";
          StateDirectoryMode = "0700";
          WorkingDirectory = stateDir;
          # Migrations run before the new code starts (docs/deployment.md).
          ExecStartPre = "${run} migrate";
          ExecStart = "${run} server";
          Restart = "on-failure";
          RestartSec = 5;

          NoNewPrivileges = true;
          PrivateTmp = true;
          ProtectHome = true;
          ProtectSystem = "strict";
        };
      };
    };
}
