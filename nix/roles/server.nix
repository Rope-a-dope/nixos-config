{ config, ... }:

{
  # Headless home server. Its services are listed by the host.
  flake.nixosModules.server =
    { pkgs, ... }:
    {
      imports = with config.flake.nixosModules; [
        base
        lan
      ];

      boot.loader.systemd-boot.configurationLimit = 5;

      # Laptops open TUIOS sessions here (`tuios attach --host`), so work
      # keeps running when the laptop sleeps or its connection drops.
      environment.systemPackages = [ pkgs.tuios ];

      # Phoenix apps hosted here are built here, so a release's bundled
      # Erlang links against this machine's Nix store.
      home-manager.users.smallv.imports = [ ../../home/beam.nix ];

      # Run the TUIOS daemon from boot, without anyone logged in. This is the
      # unit `tuios daemon install-service` writes, under the same name.
      # `tuios daemon service-status` still reports it as not installed: it
      # only looks in ~/.config/systemd/user, not /etc/systemd/user. Check it
      # with `systemctl --user status tuios-daemon` instead.
      users.users.smallv.linger = true;
      systemd.user.services.tuios-daemon = {
        description = "TUIOS daemon (tuios-daemon)";
        wantedBy = [ "default.target" ];
        unitConfig.ConditionUser = "smallv";
        serviceConfig = {
          Type = "simple";
          # A login shell gives panes the user's full environment. The
          # /run/current-system paths let `tuios restart-server` pick up a
          # new TUIOS after a rebuild.
          ExecStart = "/run/current-system/sw/bin/fish -l -c 'exec /run/current-system/sw/bin/tuios daemon --service'";
          WorkingDirectory = "/home/smallv";
          # The daemon follows the display of the client that attaches.
          UnsetEnvironment = "DISPLAY WAYLAND_DISPLAY XAUTHORITY";
          # The daemon stops its panes itself; programs started in panes, and
          # the keeper of a live upgrade, must outlive it.
          KillMode = "process";
          # kill-server exits 0 and stays stopped; a crash restarts it.
          Restart = "on-failure";
          RestartSec = 2;
        };
      };
    };
}
