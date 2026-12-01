{ ... }:

{
  flake.nixosModules.cosmicDesktop = { pkgs, ... }: {
    services.displayManager.cosmic-greeter.enable = true;
    services.desktopManager.cosmic.enable = true;

    environment.cosmic.excludePackages = with pkgs; [
      cosmic-player
      cosmic-term
      cosmic-store
    ];

    # Enable numlock on the COSMIC greeter
    systemd.tmpfiles.rules = [
      "d /var/lib/cosmic-greeter/.config 0755 cosmic-greeter cosmic-greeter -"
      "d /var/lib/cosmic-greeter/.config/cosmic 0755 cosmic-greeter cosmic-greeter -"
      "d /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp 0755 cosmic-greeter cosmic-greeter -"
      "d /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp/v1 0755 cosmic-greeter cosmic-greeter -"
      "L+ /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicComp/v1/keyboard_config - - - - /etc/cosmic-greeter-keyboard_config"
    ];

    environment.etc."cosmic-greeter-keyboard_config".text = ''
      (
        numlock_state: BootOn,
      )
    '';
  };
}
