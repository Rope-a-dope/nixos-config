{
  config,
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}:

let
  # Kakoune Lua support
  luar = pkgs.kakouneUtils.buildKakounePluginFrom2Nix {
    pname = "luar";
    version = "2024-10-29";
    src = pkgs.fetchFromGitHub {
      owner = "gustavo-hms";
      repo = "luar";
      rev = "2f430316f8fc4d35db6c93165e2e77dc9f3d0450";
      hash = "sha256-vHn/V3sfzaxaxF8OpA5jPEuPstOVwOiQrogdSGtT6X4=";
    };
  };

  # Kakoune fuzzy finder
  peneira = pkgs.kakouneUtils.buildKakounePluginFrom2Nix {
    pname = "peneira";
    version = "2024-10-29";
    src = pkgs.fetchFromGitHub {
      owner = "gustavo-hms";
      repo = "peneira";
      rev = "cd47a790f3cfce9e9dfeb7a1c4ed85433c906158";
      hash = "sha256-sEyxtNu1VEsU7Txi02ZVJirwYL7GKBh2VI7SbyVht6c=";
    };

    postPatch = ''
      # peneira-symbols needs Universal Ctags JSON output. Call it by store
      # path instead of PATH, where `ctags` is Emacs ctags or missing.
      substituteInPlace peneira.lua \
        --replace-fail '"ctags --output-format=json' \
          '"${pkgs.universal-ctags}/bin/ctags --output-format=json'

      # This config adds window/number-lines from a WinCreate hook, but a
      # picker window may lack it (e.g. already removed); don't abort over that.
      substituteInPlace peneira.kak \
        --replace-fail '    remove-highlighter window/number-lines' \
          '    try %{ remove-highlighter window/number-lines }'
    '';
  };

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

    # Standard Kakoune runtime
    ln -s ${pkgs.kakoune}/share/kak/autoload/rc $out/autoload/rc

    # Luar and Peneira
    ln -s ${luar}/share/kak/autoload/plugins/luar $out/autoload/luar
    ln -s ${peneira}/share/kak/autoload/plugins/peneira $out/autoload/peneira

    # Resolve hop-kak executable
    substituteInPlace $out/autoload/user/hop.kak \
      --replace-fail '@hop-kak@' '${pkgs.kakounePlugins.hop-kak}/share/kak/bin/hop-kak'
  '';

  home.packages = [
    pkgs.helix
    pkgs.kakoune
    # Used by Kakoune's filetype detection (rc/detection/file.kak).
    pkgs.file
    pkgs.python3
    pkgs.luajit
    kakouneKakeidoscope

    # Formatters used by Neovim's Conform (resolved through PATH, not Mason).
    pkgs.stylua
    pkgs.shfmt

    # Nix language server for Neovim and Kakoune.
    pkgs-unstable.nil

    inputs.popup-kak.packages.${pkgs.stdenv.hostPlatform.system}.default

    pkgs-unstable.kakoune-lsp
  ];
}
