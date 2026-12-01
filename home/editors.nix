{
  config,
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}:

let
  # Kakoune wrapped with the plugins from ./kak/plugins.nix
  kakoune = pkgs.wrapKakoune kakouneUnwrapped {
    plugins = builtins.attrValues (import ./kak/plugins.nix { inherit pkgs; });
  };

  # Fixes a segfault that Peneira triggers when a filtered candidate list is
  # exactly 23 bytes: https://github.com/mawww/kakoune/issues/5593
  # Remove once a Kakoune release includes the fix (this builds from source).
  kakouneUnwrapped = pkgs.kakoune-unwrapped.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./patches/kakoune-string-assign-overflow.patch ];
  });

  # Kakeidoscope executable
  kakouneKakeidoscope =
    let
      source = pkgs.fetchzip {
        url = "https://git.sr.ht/~orchid/kakeidoscope/archive/8b41d66fb705fd8ad6896b84bf2d9b51b595e72c.tar.gz";
        hash = "sha256:0ch7dlmrp3z2n81syp717x62c8a2jp1ir48ma44i8rvmyhsnx565";
      };
    in
    pkgs.rustPlatform.buildRustPackage {
      pname = "kakeidoscope";
      version = "1.0.0-unstable-2026-10-25";

      src = source;

      cargoLock.lockFile = "${source}/Cargo.lock";
    };
in
{
  # Helix configuration
  xdg.configFile."helix".source = ./helix;

  # Neovim configuration
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/home/nvim";

  # Kakoune configuration
  xdg.configFile."kak".source = pkgs.runCommand "kak-config" { } ''
    cp -r ${./kak}/. $out
    chmod -R u+w $out

    # Plugin definitions are Nix, not Kakoune config
    rm $out/plugins.nix

    # A user autoload directory replaces the runtime one, so link the standard
    # runtime scripts and the wrapper's plugins back in.
    ln -s ${kakoune}/share/kak/autoload/rc $out/autoload/rc
    ln -s ${kakoune}/share/kak/autoload/plugins $out/autoload/plugins
  '';

  home.packages = [
    pkgs.helix
    kakoune
    # Used by Kakoune's filetype detection (rc/detection/file.kak).
    pkgs.file
    pkgs.python3
    pkgs.luajit
    kakouneKakeidoscope

    # Formatters used by Neovim's Conform (resolved through PATH, not Mason).
    pkgs.stylua
    pkgs.shfmt
    # Nix formatter, used by Conform, Helix, and nil in Kakoune.
    pkgs.nixfmt

    # Neovim's tree-sitter parsers are compiled locally.
    pkgs.gcc
    pkgs.tree-sitter

    # Nix language server for Neovim and Kakoune.
    pkgs-unstable.nil

    inputs.popup-kak.packages.${pkgs.stdenv.hostPlatform.system}.default

    pkgs-unstable.kakoune-lsp
  ];
}
