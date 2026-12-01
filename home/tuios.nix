{
  inputs,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.tuios
  ];

  xdg.configFile."tuios/config.toml".source = ./files/tuios/config.toml;
}
