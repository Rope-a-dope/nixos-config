{ ... }:

{
  # Stirling PDF, reached through Caddy at https://stirling-pdf.home.arpa.
  # The desktop app on Lenovo and Acer connects to it in self-hosted mode.
  flake.nixosModules.stirlingPdf =
    { pkgs, ... }:
    {
      services.stirling-pdf = {
        enable = true;
        # Two of its integration tests (EnterpriseProcessingHttpIntegrationTest)
        # time out in the sandbox and it isn't in the binary cache, so skip them.
        package = pkgs.stirling-pdf.overrideAttrs { doCheck = false; };

        environment = {
          SERVER_ADDRESS = "127.0.0.1";
          # 8080 is taken by qBittorrent.
          SERVER_PORT = 8085;
        };
      };
    };
}
