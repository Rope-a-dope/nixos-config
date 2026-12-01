{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:
{
  imports = [
    ./claude-code.nix
  ];

  xdg.configFile."doom".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/doom";

  services.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk;
    client.enable = true;
  };

  programs.fish.interactiveShellInit = ''
    fish_add_path $HOME/.config/emacs/bin
  '';

  home.packages =
    (with pkgs; [
      gh
      gnumake
      pkgs-unstable.rust-analyzer
      pkgs-unstable.lua-language-server
      rustfmt
      lazygit
      tailwindcss-language-server

      # services.emacs runs the daemon but does not put emacs/emacsclient on PATH.
      emacs-pgtk
      discount
      shellcheck
      unzip
      wget

      inotify-tools
      nodejs
    ])
    ++ (with pkgs-unstable.beam29Packages; [
      erlang
      elixir_1_20
      (elixir-ls.override {
        elixir = elixir_1_20;
      })
      hex
      rebar3
    ]);
}
