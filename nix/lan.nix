{ ... }:

{
  # Facts about the home LAN, set once by the host and read by the services
  # that bind to or advertise it.
  flake.nixosModules.lan =
    { lib, ... }:
    {
      options.my.lan = {
        address = lib.mkOption {
          type = lib.types.str;
          example = "192.168.68.133";
          description = "This host's LAN address. Keep it fixed with a DHCP reservation.";
        };
        subnet = lib.mkOption {
          type = lib.types.str;
          example = "192.168.68.0/24";
          description = "The LAN subnet, in CIDR notation.";
        };
      };
    };
}
