{
  config,
  pkgs,
  ...
}:
{
  imports = [
    ./beam.nix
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
      rust-analyzer
      lua-language-server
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
    ++ (with pkgs.beam29Packages; [
      (elixir-ls.override {
        elixir = elixir_1_20;
      })
    ]);
}
